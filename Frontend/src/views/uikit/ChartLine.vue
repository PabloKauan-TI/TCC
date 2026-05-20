<script setup>
import { useLayout } from '@/layout/composables/layout';
import consumoService from '@/services/consumoService';
import setorService from '@/services/setorService';
import terminalService from '@/services/terminalService';
import { onMounted, ref, watch } from 'vue';

const { getPrimary, getSurface, isDarkTheme } = useLayout();

const setores = ref([]);
const selectedSetor = ref(null);
const consumos = ref([]);
const terminais = ref([]);
const lineData = ref({});
const lineOptions = ref({});

onMounted(async () => {
    const [setoresRes, terminaisRes, consumoRes] = await Promise.all([setorService.getAll(), terminalService.getAll(), consumoService.getAll()]);

    setores.value = setoresRes.data;
    terminais.value = terminaisRes.data;
    consumos.value = consumoRes.data;

    selectedSetor.value = setores.value[0]?.id || null;

    updateChartData();
    setColorOptions();
});

watch([getPrimary, getSurface, isDarkTheme, selectedSetor], () => {
    updateChartData();
    setColorOptions();
});

function updateChartData() {
    if (!selectedSetor.value) return;

    const documentStyle = getComputedStyle(document.documentElement);
    const color = documentStyle.getPropertyValue('--p-primary-500');

    const terminaisSetor = terminais.value.filter((t) => t.setor_id == selectedSetor.value);
    const terminalIds = terminaisSetor.map((t) => t.id);

    const consumosSetor = consumos.value.filter((c) => terminalIds.includes(c.terminal_id));

    const consumoPorMes = Array(12).fill(0);
    consumosSetor.forEach((c) => {
        const mes = new Date(c.date_init).getMonth();
        consumoPorMes[mes] += c.consumo || 0;
    });

    lineData.value = {
        labels: ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'],
        datasets: [
            {
                label: 'Kw/h',
                data: consumoPorMes,
                fill: false,
                backgroundColor: color,
                borderColor: color,
                tension: 0.4
            }
        ]
    };
}

function setColorOptions() {
    const documentStyle = getComputedStyle(document.documentElement);
    const textColor = documentStyle.getPropertyValue('--text-color');
    const textColorSecondary = documentStyle.getPropertyValue('--text-color-secondary');
    const surfaceBorder = documentStyle.getPropertyValue('--surface-border');

    lineOptions.value = {
        plugins: {
            legend: {
                labels: {
                    color: textColor
                }
            }
        },
        scales: {
            x: {
                ticks: {
                    color: textColorSecondary
                },
                grid: {
                    color: surfaceBorder,
                    drawBorder: false
                }
            },
            y: {
                ticks: {
                    color: textColorSecondary
                },
                grid: {
                    color: surfaceBorder,
                    drawBorder: false
                }
            }
        }
    };
}
</script>

<template>
    <div class="col-span xl:col-span-6">
        <div class="card">
            <div class="font-semibold text-xl mb-4">
                <h4>Consumo Mensal por Setor</h4>
            </div>

            <Dropdown v-model="selectedSetor" :options="setores" optionLabel="name" optionValue="id" placeholder="Selecione o setor" class="w-full md:w-20rem mb-4" />

            <Chart type="line" :data="lineData" :options="lineOptions" class="h-80" />
        </div>
    </div>
</template>
