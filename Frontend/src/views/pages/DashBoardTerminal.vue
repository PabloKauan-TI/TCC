<script setup>
import TopbarWidget from '@/components/landing/TopbarWidget.vue';
import WidgetInfo from '@/views/pages/components-terminal/WidgetInfo.vue';
import Breadcrumb from 'primevue/breadcrumb';
import { ref } from 'vue';

const breadcrumbHome = ref({
    icon: 'pi pi-home',
    to: '/system/dashboard'
});

const breadcrumbItems = ref([
    { label: 'Terminais', to: '/system/pages/crudterminal' },
    { label: 'Detalhes' } 
]);
</script>

<template>
    <Breadcrumb :home="breadcrumbHome" :model="breadcrumbItems" class="mb-6">
        <template #item="{ item, props }">
            <router-link v-if="item.to" :to="item.to" custom v-slot="{ href, navigate }">
                <a :href="href" v-bind="props.action" @click="navigate">
                    <span v-if="item.icon" :class="[item.icon, 'mr-2']" />
                    <span class="text-surface-700 dark:text-surface-0">{{ item.label }}</span>
                </a>
            </router-link>
            <a v-else :href="item.url" :target="item.target" v-bind="props.action">
                <span class="text-surface-700 dark:text-surface-0">{{ item.label }}</span>
            </a>
        </template>
        </Breadcrumb>


        <div class="grid grid-cols-12 gap-8">
            <WidgetInfo />
            <div class="col-span-12 xl:col-span-6"></div>
            <div class="col-span-12 xl:col-span-6"></div>
        </div>
</template>
