<script setup>
import FloatingConfigurator from '../FloatingConfigurator.vue';
</script>

<template>
    <FloatingConfigurator />
    <nav class="w-full flex justify-between items-center px-6 py-4 bg-white dark:bg-surface-900 shadow-md">
        <!-- LOGO + LINKS -->
        <div class="flex items-center gap-4">
            <RouterLink to="/dashboard" class="flex items-center gap-2 no-underline hover:opacity-80 transition">
                <i class="pi pi-bolt text-2xl text-primary"></i>
                <span class="dark:text-white font-medium text-2xl">Pulse Energy</span>
            </RouterLink>

            <!-- NAV LINKS -->
            <div class="hidden lg:flex items-center gap-4 ml-6">
                <RouterLink to="/dashboard" class="text-gray-700 dark:text-white hover:text-primary transition"> Dashboard </RouterLink>
                <RouterLink to="/pages/crudsetores" class="text-gray-700 dark:text-white hover:text-primary transition"> Setores </RouterLink>
                <RouterLink to="/pages/crudterminal" class="text-gray-700 dark:text-white hover:text-primary transition"> Terminal </RouterLink>
                <Button label="Login" text as="router-link" to="/auth/login" rounded />
            </div>
        </div>

        <!-- BOTÃO DE MENU MOBILE -->
        <Button
            class="lg:!hidden"
            text
            severity="secondary"
            rounded
            v-styleclass="{ selector: '@next', enterFromClass: 'hidden', enterActiveClass: 'animate-scalein', leaveToClass: 'hidden', leaveActiveClass: 'animate-fadeout', hideOnOutsideClick: true }"
        >
            <i class="pi pi-bars !text-2xl"></i>
        </Button>
    </nav>
</template>
