<script setup>
import setorService from '@/services/setorService';
import terminalService from '@/services/terminalService';
import consumoService from '@/services/consumoService';
import { onMounted, ref } from 'vue';

const loading = ref(true);
const chartData = ref({});
const chartOptions = ref({});

const cores = [
    { barra: '#f97316' }, // orange-500
    { barra: '#06b6d4' }, // cyan-500
    { barra: '#ec4899' }, // pink-500
    { barra: '#22c55e' }, // green-500
    { barra: '#a855f7' }, // purple-500
    { barra: '#14b8a6' }, // teal-500
    { barra: '#3b82f6' }  // blue-500
];

onMounted(async () => {
    loading.value = true;

    const setoresData = await setorService.getAll();
    const terminaisData = await terminalService.getAll();

    const setoresComConsumo = setoresData.data.map((setor) => ({
        ...setor,
        totalConsumo: 0
    }));

    // Somar consumo de cada terminal ao seu setor
    await Promise.all(
        terminaisData.data.map(async (terminal) => {
            try {
                const dadosRes = await consumoService.getByTerminal(terminal.id);
                const consumoTerminal = dadosRes.data.reduce((sum, d) => sum + (d.consumo || 0), 0);
                const setor = setoresComConsumo.find((s) => s.id === terminal.setor_id);
                if (setor) setor.totalConsumo += consumoTerminal;
            } catch (error) {
                console.error(`Erro ao buscar dados do terminal ${terminal.id}:`, error);
            }
        })
    );

    const consumoTotalGeral = setoresComConsumo.reduce((sum, setor) => sum + setor.totalConsumo, 0);

    let setoresProcessados = setoresComConsumo.map((setor, index) => ({
        ...setor,
        percentual: consumoTotalGeral > 0 ? (setor.totalConsumo / consumoTotalGeral) * 100 : 0,
        cor: cores[index % cores.length].barra
    }));

    // ✅ Filtra apenas setores com percentual > 0
    setoresProcessados = setoresProcessados.filter((s) => s.percentual > 0);

    // Prepara dados para o gráfico
    chartData.value = {
        labels: setoresProcessados.map((s) => s.name),
        datasets: [
            {
                data: setoresProcessados.map((s) => s.totalConsumo.toFixed(2)),
                backgroundColor: setoresProcessados.map((s) => s.cor),
                hoverBackgroundColor: setoresProcessados.map((s) => s.cor)
            }
        ]
    };

    chartOptions.value = {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
            legend: {
                position: 'bottom',
                labels: {
                    color: '#6b7280' // cor dos textos da legenda
                }
            },
            tooltip: {
                callbacks: {
                    label: (ctx) => `${ctx.label}: ${ctx.formattedValue} kWh`
                }
            }
        }
    };

    loading.value = false;
});
</script>

<template>
  <div class="card h-full flex flex-col items-center justify-center">
    <div class="font-semibold text-xl mb-4"><h4>Gastos por Setor</h4></div>

    <div v-if="loading">Carregando...</div>

    <div v-else-if="!chartData.labels?.length" class="text-gray-500 text-center">
      Nenhum consumo registrado.
    </div>

    <div v-else class="w-full h-[25rem]">
      <Chart type="pie" :data="chartData" :options="chartOptions" class="w-full h-full" />
    </div>
  </div>
</template>
