<script setup>
import TopbarWidget from '@/components/landing/TopbarWidget.vue';
import AppFooter from '@/layout/AppFooter.vue';
import setorService from '@/services/setorService';
import { FilterMatchMode } from '@primevue/core/api';
import { useToast } from 'primevue/usetoast';
import { onMounted, ref } from 'vue';

const setores = ref([]);
const setor = ref({});
const selectedSetores = ref();
const toast = useToast();
const dt = ref();

const loading = ref(true)
const setorDialog = ref(false);
const editDialog = ref(false);
const deleteSetorDialog = ref(false);
const deleteSetoresDialog = ref(false);
const submitted = ref(false);

const filters = ref({
    global: { value: null, matchMode: FilterMatchMode.CONTAINS }
});

onMounted(async () => {
    await loadSetores();
});

async function loadSetores() {
    try {
        const response = await setorService.getAll();
        setores.value = response.data;
    } catch (error) {
        toast.add({ severity: 'error', summary: 'Erro', detail: 'Falha ao carregar setores.', life: 3000 });
    } finally {
        loading.value = false;
    }
}

function openNew() {
    setor.value = {};
    submitted.value = false;
    setorDialog.value = true;
}

function editSetor(s) {
    setor.value = { ...s };
    submitted.value = false;
    editDialog.value = true;
}

function hideDialog() {
    setorDialog.value = false;
    editDialog.value = false;
    submitted.value = false;
}

async function saveSetor() {
    submitted.value = true;

    if (setor.value.name?.trim()) {
        try {
            const response = await setorService.create({
                name: setor.value.name,
                user_id: setor.value.user_id
            });

            setores.value.push(response.data);
            toast.add({ severity: 'success', summary: 'Sucesso', detail: 'Setor criado', life: 3000 });
            setorDialog.value = false;
            setor.value = {};
        } catch (error) {
            toast.add({ severity: 'error', summary: 'Erro', detail: 'Falha ao criar setor.', life: 3000 });
        }
    }
}

async function updateSetor() {
    submitted.value = true;

    if (setor.value.name?.trim()) {
        const updatedData = {
            id: setor.value.id,
            name: setor.value.name,
            user_id: setor.value.user_id
        };

        try {
            await setorService.update(setor.value.id, updatedData);
            const index = findIndexById(setor.value.id);
            setores.value[index] = updatedData;
            toast.add({ severity: 'success', summary: 'Sucesso', detail: 'Setor atualizado', life: 3000 });
            editDialog.value = false;
            setor.value = {};
        } catch (error) {
            toast.add({ severity: 'error', summary: 'Erro', detail: 'Falha ao atualizar setor.', life: 3000 });
        }
    }
}

function confirmDeleteSetor(s) {
    setor.value = s;
    deleteSetorDialog.value = true;
}

async function deleteSetor() {
    try {
        await setorService.remove(setor.value.id);
        setores.value = setores.value.filter((val) => val.id !== setor.value.id);
        deleteSetorDialog.value = false;
        setor.value = {};
        toast.add({ severity: 'success', summary: 'Sucesso', detail: 'Setor excluído', life: 3000 });
    } catch (error) {
        toast.add({ severity: 'error', summary: 'Erro', detail: 'Falha ao excluir setor.', life: 3000 });
    }
}

function confirmDeleteSelected() {
    deleteSetoresDialog.value = true;
}

async function deleteSelectedSetores() {
    try {
        for (const s of selectedSetores.value) {
            await setorService.remove(s.id);
        }
        setores.value = setores.value.filter((val) => !selectedSetores.value.includes(val));
        deleteSetoresDialog.value = false;
        selectedSetores.value = null;
        toast.add({ severity: 'success', summary: 'Sucesso', detail: 'Setores excluídos', life: 3000 });
    } catch (error) {
        toast.add({ severity: 'error', summary: 'Erro', detail: 'Falha ao excluir setores.', life: 3000 });
    }
}

function findIndexById(id) {
    return setores.value.findIndex((s) => s.id === id);
}

function exportCSV() {
    dt.value.exportCSV();
}
</script>

<template>
            <div class="card">
                <Toolbar class="mb-6">
                    <template #start>
                        <Button label="Novo" icon="pi pi-plus" severity="secondary" class="mr-2" @click="openNew" />
                        <Button label="Excluir" icon="pi pi-trash" severity="secondary" @click="confirmDeleteSelected" :disabled="!selectedSetores || !selectedSetores.length" />
                    </template>
                    <template #end>
                        <Button label="Exportar" icon="pi pi-upload" severity="secondary" @click="exportCSV($event)" />
                    </template>
                </Toolbar>

                <!-- Skeleton Rows -->
        <div v-if="loading" class="space-y-3">
            <div v-for="n in 10" :key="n" class="flex gap-4 items-center">
                <Skeleton class="w-8 h-8 rounded" /> <!-- checkbox -->
                <Skeleton class="flex-1 h-6" />
                <Skeleton class="w-32 h-6" />
                <Skeleton class="w-32 h-6" />
                <Skeleton class="w-32 h-6" />
                <Skeleton class="w-32 h-6" />
                <Skeleton class="w-24 h-8 rounded" />
            </div>
        </div>

                <DataTable
                    v-else
                    ref="dt"
                    v-model:selection="selectedSetores"
                    :value="setores"
                    dataKey="id"
                    :paginator="true"
                    :rows="10"
                    :filters="filters"
                    paginatorTemplate="FirstPageLink PrevPageLink PageLinks NextPageLink LastPageLink CurrentPageReport RowsPerPageDropdown"
                    :rowsPerPageOptions="[5, 10, 25]"
                    currentPageReportTemplate="Mostrando {first} a {last} de {totalRecords} setores"
                >
                    <template #header>
                        <div class="flex flex-wrap gap-2 items-center justify-between">
                            <h4 class="m-0">Gerenciar Setores</h4>
                            <IconField>
                                <InputIcon>
                                    <i class="pi pi-search" />
                                </InputIcon>
                                <InputText v-model="filters['global'].value" placeholder="Buscar..." />
                            </IconField>
                        </div>
                    </template>

                    <Column selectionMode="multiple" style="width: 3rem" :exportable="false" />
                    <Column field="name" header="Nome" sortable />

                    <Column :exportable="false" style="min-width: 12rem">
                        <template #body="slotProps">
                            <div class="flex gap-2">
                                <Button icon="pi pi-pencil" outlined rounded @click="editSetor(slotProps.data)" />
                                <Button icon="pi pi-trash" outlined rounded severity="danger" @click="confirmDeleteSetor(slotProps.data)" />
                            </div>
                        </template>
                    </Column>
                </DataTable>

                <!-- Dialog: Novo -->
                <Dialog v-model:visible="setorDialog" :style="{ width: '450px' }" header="Novo Setor" :modal="true">
                    <div class="flex flex-col gap-4">
                        <div>
                            <label class="block font-bold mb-2">Nome</label>
                            <InputText v-model.trim="setor.name" required autofocus :invalid="submitted && !setor.name" />
                            <small v-if="submitted && !setor.name" class="text-red-500">Nome é obrigatório.</small>
                        </div>
                    </div>
                    <template #footer>
                        <Button label="Cancelar" icon="pi pi-times" text @click="hideDialog" />
                        <Button label="Salvar" icon="pi pi-check" @click="saveSetor" />
                    </template>
                </Dialog>

                <!-- Dialog: Editar -->
                <Dialog v-model:visible="editDialog" :style="{ width: '450px' }" header="Editar Setor" :modal="true">
                    <div class="flex flex-col gap-4">
                        <div>
                            <label class="block font-bold mb-2">Nome</label>
                            <InputText v-model.trim="setor.name" required autofocus :invalid="submitted && !setor.name" />
                            <small v-if="submitted && !setor.name" class="text-red-500">Nome é obrigatório.</small>
                        </div>
                    </div>
                    <template #footer>
                        <Button label="Cancelar" icon="pi pi-times" text @click="editDialog = false" />
                        <Button label="Salvar" icon="pi pi-check" @click="updateSetor" />
                    </template>
                </Dialog>

                <!-- Dialog: Deletar -->
                <Dialog v-model:visible="deleteSetorDialog" :style="{ width: '450px' }" header="Confirmação" :modal="true">
                    <div class="flex items-center gap-4">
                        <i class="pi pi-exclamation-triangle text-3xl" />
                        <span
                            >Deseja excluir o setor <b>{{ setor.name }}</b
                            >?</span
                        >
                    </div>
                    <template #footer>
                        <Button label="Não" icon="pi pi-times" text @click="deleteSetorDialog = false" />
                        <Button label="Sim" icon="pi pi-check" @click="deleteSetor" />
                    </template>
                </Dialog>

                <!-- Dialog: Deletar Selecionados -->
                <Dialog v-model:visible="deleteSetoresDialog" :style="{ width: '450px' }" header="Confirmação" :modal="true">
                    <div class="flex items-center gap-4">
                        <i class="pi pi-exclamation-triangle text-3xl" />
                        <span>Deseja excluir os setores selecionados?</span>
                    </div>
                    <template #footer>
                        <Button label="Não" icon="pi pi-times" text @click="deleteSetoresDialog = false" />
                        <Button label="Sim" icon="pi pi-check" text @click="deleteSelectedSetores" />
                    </template>
                </Dialog>
            </div>

<!--         <AppFooter />
    </div> -->
</template>
