import AppLayout from '@/layout/AppLayout.vue';
import Dashboard from '@/views/Dashboard.vue';
import CrudSetores from '@/views/pages/CrudSetores.vue';
import CrudAparelhos from '@/views/pages/CrudAparelhos.vue';
import { createRouter, createWebHistory } from 'vue-router';

const router = createRouter({
    history: createWebHistory(import.meta.env.BASE_URL),
    routes: [
        {
            path: '/',
            component: () => import('@/views/pages/auth/Login.vue')
        },
        {
            path:'/system',
            component: AppLayout,
            children: [
                {
                    path: 'dashboard',
                    name: 'dashboard',
                    component: Dashboard
                },
                {
                    path: 'pages/',
                    children: [
                        {
                            path: 'empty',
                            name: 'empty',
                            component: () => import('@/views/pages/Empty.vue')
                        },
                        {
                            path: 'crudsetores',
                            name: 'crudsetores',
                            component: CrudSetores
                        },
                        {
                            path: 'crudaparelhos',
                            name: 'crudaparelhos',
                            component: CrudAparelhos
                        },
                        {
                            path: 'crudterminal',
                            name: 'crudterminal',
                            component: () => import('@/views/pages/CrudTerminal.vue')
                        },
                        {
                            path: 'dashboard-terminal/:id',
                            name: 'dashboardTerminal',
                            component: () => import('@/views/pages/DashBoardTerminal.vue')
                        }
                    ]
                
                }

            ]
        },
        {
            path: '/auth/access',
            name: 'accessDenied',
            component: () => import('@/views/pages/auth/Access.vue')
        },
        {
            path: '/auth/error',
            name: 'error',
            component: () => import('@/views/pages/auth/Error.vue')
        },
        {
            path: '/pages/notfound',
            name: 'notfound',
            component: () => import('@/views/pages/NotFound.vue')
        }
    ]
});

export default router;
