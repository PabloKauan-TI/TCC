<script setup>
import { useLayout } from '@/layout/composables/layout';
// Assumindo que estes serviços retornam dados estruturados
import consumoService from '@/services/consumoService';
import setorService from '@/services/setorService';
import terminalService from '@/services/terminalService';
import { format, parseISO, subDays } from 'date-fns';
import { ptBR } from 'date-fns/locale';
import { onMounted, ref, watch } from 'vue';

const { getPrimary, getSurface, isDarkTheme } = useLayout();

// --- Consumo Mensal Total ---
const chartData = ref(null);
const chartOptions = ref(null);

// --- Análise Diária por Setor ---
const gastoPorSetorDia = ref(null);
const setorMaisGastadorDiario = ref([]);

// --- Fluxo Horário do Setor Vencedor ---
const chartGastoHorarioData = ref(null);
const chartGastoHorarioOptions = ref(null);
const setorVencedorDiaAnterior = ref('');
// Define o dia anterior para análise
const diaAnterior = format(subDays(new Date(), 1), 'yyyy-MM-dd');

// --- Funções de Agregação e Processamento ---

/**
 * Agrupa o consumo total por mês/ano para o gráfico principal.
 */
function agruparConsumoPorMes(consumos) {
    const agrupado = {};

    consumos.forEach((c) => {
        if (!c.data || !c.consumo) return;

        const data = parseISO(c.data);
        // Usando a chave única para garantir ordenação correta
        const mesAno = format(data, 'yyyy/MM', { locale: ptBR });

        if (!agrupado[mesAno]) agrupado[mesAno] = 0;

        agrupado[mesAno] += c.consumo;
    });

    const labelsOrdenadas = Object.keys(agrupado).sort();
    const dados = labelsOrdenadas.map((label) => agrupado[label]);

    // Formatando as labels para exibição (ex: Dez/2023)
    const labelsFormatadas = labelsOrdenadas.map(label => {
        const [ano, mes] = label.split('/');
        return format(new Date(ano, mes - 1, 1), 'MMM/yyyy', { locale: ptBR });
    });

    return {
        labels: labelsFormatadas,
        dados
    };
}

/**
 * Calcula o consumo total por (Setor, Dia) e encontra o setor mais gastador para cada dia.
 * Retorna o objeto de gasto detalhado e a lista do setor vencedor diário.
 */
function calcularGastoPorSetorDia(todosConsumos, mapaTerminais) {
    // { '2023-11-01': { 'Setor A': 100, 'Setor B': 50 }, ... }
    const gastoPorDiaSetor = {}; 

    todosConsumos.forEach((c) => {
        if (!c.data || !c.consumo || !c.terminal_id) return;

        const setorId = mapaTerminais[c.terminal_id];
        if (!setorId) return;

        const dia = format(parseISO(c.data), 'yyyy-MM-dd');

        if (!gastoPorDiaSetor[dia]) {
            gastoPorDiaSetor[dia] = {};
        }
        if (!gastoPorDiaSetor[dia][setorId]) {
            gastoPorDiaSetor[dia][setorId] = 0;
        }

        gastoPorDiaSetor[dia][setorId] += c.consumo;
    });

    // Encontrar o Setor Mais Gastador por Dia
    const maisGastador = [];

    Object.keys(gastoPorDiaSetor).sort().forEach((dia) => {
        let maxConsumo = -1;
        let setorGanhador = 'N/A';
        const gastosDoDia = gastoPorDiaSetor[dia];

        // Itera sobre os setores para encontrar o máximo
        Object.keys(gastosDoDia).forEach((setorId) => {
            const consumo = gastosDoDia[setorId];
            if (consumo > maxConsumo) {
                maxConsumo = consumo;
                setorGanhador = setorId;
            }
        });

        maisGastador.push({
            dia: format(parseISO(dia), 'dd/MM/yyyy'),
            setorId: setorGanhador,
            consumo: maxConsumo.toFixed(2)
        });
    });

    gastoPorSetorDia.value = gastoPorDiaSetor;
    setorMaisGastadorDiario.value = maisGastador;


    
    // Retorna o objeto completo para ser usado na próxima etapa
    return { gastoPorDiaSetor, maisGastador };
}

/**
 * Encontra o setor com maior consumo TOTAL no dia anterior.
 */
function getSetorMaisGastadorNoDiaAnterior(gastoPorDiaSetor) {
    if (!gastoPorDiaSetor || !gastoPorDiaSetor[diaAnterior]) {
        return null;
    }
    
    const gastosDoDia = gastoPorDiaSetor[diaAnterior];
    let maxConsumo = -1;
    let setorGanhador = null;

    Object.keys(gastosDoDia).forEach((setorId) => {
        const consumo = gastosDoDia[setorId];
        if (consumo > maxConsumo) {
            maxConsumo = consumo;
            setorGanhador = setorId;
        }
    });

    return setorGanhador;
}

async function nomeSetorr(maisGastador) {
    nomeSetor = await setorService.get(maisGastador.value.setorId);
    return nomeSetor;
}

/**
 * Agrupa o consumo por hora (HH:00) para um setor e dia específicos.
 */
function agruparConsumoPorHora(consumos, setorIdVencedor, mapaTerminais) {
    const consumoHorario = {}; // { '08': 10, '09': 15, ... }
    
    // Inicializa todas as 24 horas a zero
    for (let h = 0; h < 24; h++) {
        consumoHorario[h.toString().padStart(2, '0')] = 0;
    }

    consumos.forEach((c) => {
        if (!c.data || !c.consumo || !c.terminal_id) return;
        
        const setorId = mapaTerminais[c.terminal_id];
        const data = parseISO(c.data);
        const diaConsumo = format(data, 'yyyy-MM-dd');
        const horaConsumo = format(data, 'HH'); // Ex: '08', '15'

        // Filtra pelo setor vencedor e pelo dia anterior
        if (setorId === setorIdVencedor && diaConsumo === diaAnterior) {
             consumoHorario[horaConsumo] += c.consumo;
        }
    });

    // Gera os labels e dados ordenados
    const labels = Object.keys(consumoHorario).sort().map(h => `${h}:00`);
    const dados = labels.map(label => consumoHorario[label.substring(0, 2)]);

    return { labels, dados };
}

// --- Configuração dos Dados dos Gráficos ---

async function setChartData(todosConsumos) {
     const documentStyle = getComputedStyle(document.documentElement);
     const { labels, dados } = agruparConsumoPorMes(todosConsumos);

    return {
        labels,
        datasets: [
            {
                type: 'line', 
                label: 'Kw/h Total Mensal',
                borderColor: documentStyle.getPropertyValue('--p-primary-400'),
                backgroundColor: 'transparent', 
                tension: 0.4, 
                data: dados
            }
        ]
    };
}

async function setChartGastoHorarioData(todosConsumos, mapaTerminais, setorIdVencedor) {
    const documentStyle = getComputedStyle(document.documentElement);
    
    if (!setorIdVencedor) {
        chartGastoHorarioData.value = null;
        return;
    }

    const { labels, dados } = agruparConsumoPorHora(todosConsumos, setorIdVencedor, mapaTerminais);

    chartGastoHorarioData.value = {
        labels,
        datasets: [
            {
                type: 'line',
                label: `Kw/h - ${setorIdVencedor} (${format(parseISO(diaAnterior), 'dd/MM/yyyy')})`,
                borderColor: documentStyle.getPropertyValue('--p-cyan-500'), // Destaque para a linha
                backgroundColor: documentStyle.getPropertyValue('--p-cyan-200'),
                fill: true, // Preenche a área abaixo da linha
                tension: 0.2,
                data: dados
            }
        ]
    };
}

function setChartOptions() {
    const documentStyle = getComputedStyle(document.documentElement);
    const borderColor = documentStyle.getPropertyValue('--surface-border');
    const textMutedColor = documentStyle.getPropertyValue('--text-color-secondary');

    return {
        maintainAspectRatio: false,
        aspectRatio: 0.8,
        scales: {
            x: {
                stacked: true, 
                ticks: { color: textMutedColor },
                grid: { color: 'transparent', borderColor: 'transparent' }
            },
            y: {
                stacked: true, 
                ticks: { color: textMutedColor },
                grid: { color: borderColor, borderColor: 'transparent', drawTicks: false }
            }
        }
    };
}

function setChartGastoHorarioOptions() {
    const documentStyle = getComputedStyle(document.documentElement);
    const borderColor = documentStyle.getPropertyValue('--surface-border');
    const textMutedColor = documentStyle.getPropertyValue('--text-color-secondary');

    return {
        maintainAspectRatio: false,
        aspectRatio: 0.8,
        plugins: {
            legend: {
                labels: { color: textMutedColor }
            }
        },
        scales: {
            x: {
                title: { display: true, text: 'Hora do Dia', color: textMutedColor },
                ticks: { color: textMutedColor },
                grid: { color: borderColor, borderColor: 'transparent' }
            },
            y: {
                title: { display: true, text: 'Consumo (Kw/h)', color: textMutedColor },
                ticks: { color: textMutedColor },
                grid: { color: borderColor, borderColor: 'transparent' }
            }
        }
    };
}

// --- Lógica Principal de Carga de Dados ---

async function loadData() {
    const { data: terminais } = await terminalService.getAll();
    const { data: setores } = await setorService.getAll();

    // 🔥 Mapeia ID → Nome do Setor
    const mapaSetores = setores.reduce((acc, s) => {
        acc[s.id] = s.name;
        return acc;
    }, {});

    // 🔥 Mapeia Terminal → Nome do Setor
    const mapaTerminais = terminais.reduce((acc, t) => {
        acc[t.id] = mapaSetores[t.setor_id] || 'Setor Desconhecido';
        return acc;
    }, {});

    // 2. Puxa todos os consumos
    let todosConsumos = [];

    await Promise.all(
        terminais.map(async (terminal) => {
            try {
                const res = await consumoService.getByTerminal(terminal.id);
                todosConsumos.push(...res.data);
            } catch (err) {
                console.error(`Erro ao buscar dados do terminal ${terminal.id}`, err);
            }
        })
    );

    // 3. Cálculos gerais
    const { gastoPorDiaSetor } = calcularGastoPorSetorDia(todosConsumos, mapaTerminais);

    // 4. Setor vencedor
    const setorVencedor = getSetorMaisGastadorNoDiaAnterior(gastoPorDiaSetor);
    setorVencedorDiaAnterior.value = setorVencedor; // ← agora é nome

    // 5. Gráfico horário
    await setChartGastoHorarioData(todosConsumos, mapaTerminais, setorVencedor);

    // 6. Gráfico mensal
    chartData.value = await setChartData(todosConsumos);
}

// --- Hooks de Ciclo de Vida e Reatividade ---

onMounted(async () => {
    await loadData(); 
    chartOptions.value = setChartOptions(); // Opções do gráfico mensal
    chartGastoHorarioOptions.value = setChartGastoHorarioOptions(); // Opções do gráfico horário
});

watch([getPrimary, getSurface, isDarkTheme], async () => {
    await loadData(); 
    chartOptions.value = setChartOptions();
    chartGastoHorarioOptions.value = setChartGastoHorarioOptions();
});
</script>

<template>
            <div class="card">
                <div class="font-semibold text-xl mb-4">
                    <h4>
                        Fluxo de Gasto
                    </h4>
                </div>
                
                <div v-if="chartGastoHorarioData">
                    <Chart 
                        type="line" 
                        :data="chartGastoHorarioData" 
                        :options="chartGastoHorarioOptions" 
                        class="h-[30rem]" 
                    />
                </div>
                <div v-else class="flex flex-col gap-2 text-center text-color-secondary items-center justify-center mb-10 h-[24.2rem]" style="margin-top: 60px;">
                    <i class="pi pi-exclamation-circle" style="font-size: 2rem"></i>
                    <p>Nenhum dado de consumo para o setor mais gastador do dia anterior ({{ format(subDays(new Date(), 1), 'dd/MM/yyyy') }}) encontrado.</p>
                </div>
            </div>
</template>