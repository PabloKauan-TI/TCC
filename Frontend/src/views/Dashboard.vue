<script setup>
import GastoMaiorDiario from '@/components/dashboard/GastoMaiorDiario.vue';
import GastoPorSetores from '@/components/dashboard/GastoPorSetores.vue';
import GastoSetorPrincipal from '@/components/dashboard/GastoSetorPrincipal.vue';
import GastosPorD from '@/components/dashboard/GastosPorD.vue';
import GraficoMensal from '@/components/dashboard/GraficoMensal.vue';
import WidgetInfo from '@/components/dashboard/WidgetInfo.vue';
</script>

<template>
    <div class="flex-grow">
        <div class="grid grid-cols-12 gap-8">
            <WidgetInfo />

            <div class="flex flex-row gap-8 col-span-12">
                <div class="flex-1">
                    <GastoPorSetores />
                </div>
                <div class="flex-1">
                    <GraficoMensal />
                </div>
            </div>

            <div class="col-span-12 xl:col-span-6">
                <GastoSetorPrincipal />
            </div>
            <div class="col-span-12 xl:col-span-6">
                <GastoMaiorDiario />
            </div>
            <div class="col-span-12">
                <GastosPorD />
            </div>

        </div>
    </div>
</template>
