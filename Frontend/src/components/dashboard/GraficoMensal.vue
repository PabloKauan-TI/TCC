<script setup>
import { useLayout } from '@/layout/composables/layout';
import consumoService from '@/services/consumoService';
import terminalService from '@/services/terminalService';
import { format, parseISO } from 'date-fns';
import { ptBR } from 'date-fns/locale';
import { onMounted, ref, watch } from 'vue';

const { getPrimary, getSurface, isDarkTheme } = useLayout();

const chartData = ref(null);
const chartOptions = ref(null);

// Agrupa todos os consumos por mês/ano
function agruparConsumoPorMes(consumos) {
    const agrupado = {};

    consumos.forEach((c) => {
        if (!c.data || !c.consumo) return;

        const data = parseISO(c.data);
        const mesAno = format(data, 'MMM/yyyy', { locale: ptBR });

        if (!agrupado[mesAno]) agrupado[mesAno] = 0;

        agrupado[mesAno] += c.consumo;
    });

    const labelsOrdenadas = Object.keys(agrupado).sort((a, b) => {
        const [m1, y1] = a.split('/');
        const [m2, y2] = b.split('/');
        return new Date(`${y1}-${m1}-01`) - new Date(`${y2}-${m2}-01`);
    });

    const dados = labelsOrdenadas.map((label) => agrupado[label]);

    return {
        labels: labelsOrdenadas,
        dados
    };
}

async function setChartData() {
    const documentStyle = getComputedStyle(document.documentElement);

    // 🔄 Puxa todos os terminais
    const { data: terminais } = await terminalService.getAll();

    // 🔄 Puxa todos os dados por terminal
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

    const { labels, dados } = agruparConsumoPorMes(todosConsumos);

    return {
        labels,
        datasets: [
            {
                type: 'bar',
                label: 'Kw/h',
                backgroundColor: documentStyle.getPropertyValue('--p-primary-400'),
                data: dados,
                barThickness: 32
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
                ticks: {
                    color: textMutedColor
                },
                grid: {
                    color: 'transparent',
                    borderColor: 'transparent'
                }
            },
            y: {
                stacked: true,
                ticks: {
                    color: textMutedColor
                },
                grid: {
                    color: borderColor,
                    borderColor: 'transparent',
                    drawTicks: false
                }
            }
        }
    };
}

onMounted(async () => {
    chartData.value = await setChartData();
    chartOptions.value = setChartOptions();
});

watch([getPrimary, getSurface, isDarkTheme], async () => {
    chartData.value = await setChartData();
    chartOptions.value = setChartOptions();
});
</script>

<template>
    <div class="card" style="height: 100%;">
        <div class="font-semibold text-xl mb-4"><h4>Kw/h Por Mês</h4></div>
        <Chart type="bar" :data="chartData" :options="chartOptions" class="h-[25rem]" />
    </div>
</template>
