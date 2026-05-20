<script setup>
import consumoService from '@/services/consumoService';
import setorService from '@/services/setorService';
import terminalService from '@/services/terminalService';
import { computed, onMounted, ref } from 'vue';

const totalSetores = ref(0);
const totalTerminais = ref(0);
const totalConsumoKw = ref(0);
const totalGasto = ref(0); // em reais
const totalAparelhos = ref(0); // quantidade_aparelhos somada dos setores

onMounted(async () => {
    const [setoresRes, terminaisRes] = await Promise.all([setorService.getAll(), terminalService.getAll()]);

    totalSetores.value = setoresRes.data.length;
    totalTerminais.value = terminaisRes.data.length;

    totalAparelhos.value = setoresRes.data.reduce((acc, setor) => acc + (setor.quantidade_aparelhos || 0), 0);

    const terminais = terminaisRes.data;

    let consumoTotal = 0;

    // Busca os dados de consumo de todos os terminais
    await Promise.all(
        terminais.map(async (terminal) => {
            try {
                const res = await consumoService.getByTerminal(terminal.id);
                const dados = res.data;
                const soma = dados.reduce((acc, d) => acc + (d.consumo || 0), 0);
                consumoTotal += soma;
            } catch (error) {
                console.error(`Erro ao buscar dados do terminal ${terminal.id}:`, error);
            }
        })
    );

    totalConsumoKw.value = consumoTotal;
    totalGasto.value = consumoTotal * 0.7;
});

const infoWidgets = computed(() => [
    {
        label: 'Setores',
        value: totalSetores.value,
        icon: 'pi pi-shop',
        color: 'text-blue-500',
        bgColor: 'bg-blue-100 dark:bg-blue-400/10'
    },
    {
        label: 'Gastos',
        value: `R$ ${totalGasto.value.toFixed(2)}`,
        icon: 'pi pi-dollar',
        color: 'text-orange-500',
        bgColor: 'bg-orange-100 dark:bg-orange-400/10'
    },
    {
        label: 'Consumo Total',
        value: `${totalConsumoKw.value.toFixed(1)} Kw/h`,
        icon: 'pi pi-chart-line',
        color: 'text-cyan-500',
        bgColor: 'bg-cyan-100 dark:bg-cyan-400/10'
    },
    {
        label: 'Aparelhos',
        value: totalTerminais.value,
        icon: 'pi pi-sitemap',
        color: 'text-purple-500',
        bgColor: 'bg-purple-100 dark:bg-purple-400/10'
    }
]);
</script>

<template>
    <div class="col-span-12 lg:col-span-6 xl:col-span-3" v-for="info in infoWidgets" :key="info.label">
        <div class="card mb-0">
            <div class="flex justify-between mb-4">
                <div>
                    <span class="block text-muted-color font-medium mb-4">
                        {{ info.label }}
                    </span>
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
