<script setup>
import FloatingConfigurator from '@/components/FloatingConfigurator.vue';
import router from '@/router';
import { csrf } from '@/services/api';
import userService from '@/services/userService';
import 'primeicons/primeicons.css';
import { Toast, useToast } from 'primevue';

import { ref } from 'vue';

const toast = useToast();
const email1 = ref('');
const password1 = ref('');
const checked = ref(false);

async function login() {
    try {
        await csrf();

        const response = await userService.login({
            email: email1.value,
            password: password1.value
        });

        sessionStorage.setItem('user', JSON.stringify(response.data.user));

        router.push('/system/dashboard');
    } catch (error) {
        const message = error.response?.data?.message || 'Nao foi possivel fazer login. Verifique a API e tente novamente.';

        toast.add({
            severity: 'error',
            summary: 'Erro no login',
            detail: message,
            life: 4000
        });
    }
}
</script>

<template>
    <Toast />
    <FloatingConfigurator />
    <div
        class="bg-surface-50 dark:bg-surface-950 flex items-center justify-center min-h-screen min-w-[100vw] overflow-hidden">
        <div class="flex flex-col items-center justify-center">
            <div
                style="border-radius: 56px; padding: 0.3rem; background: linear-gradient(180deg, var(--primary-color) 10%, rgba(33, 150, 243, 0) 30%)">
                <div class="w-full bg-surface-0 dark:bg-surface-900 py-20 px-8 sm:px-20" style="border-radius: 53px">
                    <div class="text-center mb-8">
                        <i class="pi pi-user mb-8" style="color: 'var(--primary-color)'; font-size: 3rem"></i>
                        <div class="text-surface-900 dark:text-surface-0 text-3xl font-medium mb-4">Welcome to Pulse
                            Energy!</div>
                        <span class="text-muted-color font-medium">Entre para Continuar</span>
                    </div>

                    <div>
                        <label for="email1"
                            class="block text-surface-900 dark:text-surface-0 text-xl font-medium mb-2">Email</label>
                        <InputText id="email1" type="text" placeholder="Email address" class="w-full md:w-[30rem] mb-8"
                            v-model="email1" />

                        <label for="password1"
                            class="block text-surface-900 dark:text-surface-0 font-medium text-xl mb-2">Password</label>
                        <Password id="password1" v-model="password1" placeholder="Password" :toggleMask="true"
                            class="mb-4" fluid :feedback="false"></Password>

                        <div class="flex items-center justify-between mt-2 mb-8 gap-8">
                            <span class="font-medium no-underline ml-2 text-right cursor-pointer text-primary">Esqueceu
                                sua Senha?</span>
                        </div>
                        <Button label="Entrar" class="w-full" @click="login"></Button>
                    </div>
                </div>
            </div>
        </div>
    </div>
</template>

<style scoped>
.pi-eye {
    transform: scale(1.6);
    margin-right: 1rem;
}

.pi-eye-slash {
    transform: scale(1.6);
    margin-right: 1rem;
}
</style>
