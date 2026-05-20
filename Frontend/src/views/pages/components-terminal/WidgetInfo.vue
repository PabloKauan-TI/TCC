<script setup>
import consumoService from '@/services/consumoService';
import setorService from '@/services/setorService';
import terminalService from '@/services/terminalService';
import { computed, onMounted, ref } from 'vue';
import { useRoute } from 'vue-router';

const route = useRoute();
const terminalId = Number(route.params.id);
const nomeTerminal = ref('');
const aparelho = ref('');

const setor = ref(null);
const consumoTotal = ref(0);
const gastoTotal = ref(0);
const quantidadeAparelhos = ref(0);

const mediaW = ref(0);
const mediaT = ref(0);
const mediaPF = ref(0);
const mediaVA = ref(0);

onMounted(async () => {
    try {
        const [terminalRes, setoresRes, consumoRes] = await Promise.all([terminalService.get(terminalId), setorService.getAll(), consumoService.getByTerminal(terminalId)]);

        const terminal = terminalRes.data;
        nomeTerminal.value = terminal.name || '-';
        aparelho.value = terminal.aparelho || '-';

        const setorDoTerminal = setoresRes.data.find((s) => s.id === terminal.setor_id);
        if (!setorDoTerminal) return;

        setor.value = setorDoTerminal;
        quantidadeAparelhos.value = setorDoTerminal.quantidade_aparelhos || 0;

        const consumos = consumoRes.data;
        consumoTotal.value = consumos.reduce((acc, c) => acc + (c.consumo || 0), 0);
        gastoTotal.value = consumoTotal.value * 0.7;

        if (consumos.length > 0) {
            mediaW.value = consumos.reduce((acc, c) => acc + (c.med_w || 0), 0) / consumos.length;
            mediaT.value = consumos.reduce((acc, c) => acc + (c.med_t || 0), 0) / consumos.length;
            mediaPF.value = consumos.reduce((acc, c) => acc + (c.med_pf || 0), 0) / consumos.length;
            mediaVA.value = consumos.reduce((acc, c) => acc + (c.med_VA || 0), 0) / consumos.length;
        }
    } catch (error) {
        console.error('Erro ao carregar dados do terminal:', error);
    }
});

const infoWidgets = computed(() => [
    {
        label: 'Terminal',
        value: nomeTerminal.value,
        icon: 'pi pi-server',
        color: 'text-teal-500',
        bgColor: 'bg-teal-100 dark:bg-teal-400/10'
    },
    {
        label: 'Setor',
        value: setor.value?.name || '-',
        icon: 'pi pi-tag',
        color: 'text-blue-500',
        bgColor: 'bg-blue-100 dark:bg-blue-400/10'
    },

    {
        label: 'Gasto',
        value: `R$ ${gastoTotal.value.toFixed(2)}`,
        icon: 'pi pi-dollar',
        color: 'text-orange-500',
        bgColor: 'bg-orange-100 dark:bg-orange-400/10'
    },
    {
        label: 'Consumo',
        value: `${consumoTotal.value.toFixed(1)} Kw/h`,
        icon: 'pi pi-gauge',
        color: 'text-cyan-500',
        bgColor: 'bg-cyan-100 dark:bg-cyan-400/10'
    },
    /* {
        label: 'Aparelho',
        value: quantidadeAparelhos.value,
        icon: 'pi pi-sitemap',
        color: 'text-purple-500',
        bgColor: 'bg-purple-100 dark:bg-purple-400/10'
    }, */
    {
        label: 'Potência',
        value: `${mediaW.value.toFixed(2)} W`,
        icon: 'pi pi-bolt',
        color: 'text-green-500',
        bgColor: 'bg-green-100 dark:bg-green-400/10'
    },
    {
        label: 'Tensão',
        value: `${mediaT.value.toFixed(2)}`,
        icon: 'pi pi-wave-pulse',
        color: 'text-red-500',
        bgColor: 'bg-red-100 dark:bg-red-400/10'
    },
    {
        label: 'Fator de Potência',
        value: `${mediaPF.value.toFixed(2)}`,
        icon: 'pi pi-percentage',
        color: 'text-yellow-500',
        bgColor: 'bg-yellow-100 dark:bg-yellow-400/10'
    },
    {
        label: 'Média VA',
        value: `${mediaVA.value.toFixed(2)} VA`,
        icon: 'pi pi-chart-line',
        color: 'text-indigo-500',
        bgColor: 'bg-indigo-100 dark:bg-indigo-400/10'
    }
]);
</script>

<template>
    <div class="col-span-12 lg:col-span-6 xl:col-span-3" v-for="info in infoWidgets" :key="info.label">
        <div class="card mb-0">
            <div class="flex justify-between mb-4">
                <div>
                    <span class="block text-muted-color font-medium mb-4">{{ info.label }}</span>
                    <div class="text-surface-900 dark:text-surface-0 font-medium text-xl">
                        {{ info.value }}
                    </div>
                </div>
                <div class="flex items-center justify-center rounded-border" :class="info.bgColor" style="width: 2.5rem; height: 2.5rem">
                    <i :class="`${info.icon} ${info.color} !text-xl`"></i>
                </div>
            </div>
        </div>
    </div>
</template>
