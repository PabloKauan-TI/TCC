<script setup>
import aparelhoService from '@/services/aparelhoService';
import setorService from '@/services/setorService';
import terminalService from '@/services/terminalService';
import { FilterMatchMode } from '@primevue/core/api';
import { useToast } from 'primevue/usetoast';
import { onMounted, ref } from 'vue';
import { useRouter } from 'vue-router';

const router = useRouter();
const toast = useToast();

const terminais = ref([]);
const setores = ref([]);
const aparelhos = ref([]);
const terminal = ref({});
const selectedTerminais = ref();
const filters = ref({
    global: { value: null, matchMode: FilterMatchMode.CONTAINS }
});
const dt = ref();

const terminalDialog = ref(false);
const editDialog = ref(false);
const deleteTerminalDialog = ref(false);
const deleteTerminaisDialog = ref(false);
const submitted = ref(false);
const loading = ref(true);

onMounted(() => {
    loadTerminais();
});

async function loadTerminais() {
    try {
        loading.value = true;
        const [{ data }, { data: setoresData }, { data: aparelhosData }] = await Promise.all([
            terminalService.getAll(),
            setorService.getAll(),
            aparelhoService.getAll()
        ]);
        setores.value = setoresData;
        aparelhos.value = aparelhosData;
        terminais.value = data;
    } catch (error) {
        console.error('Erro ao carregar terminais:', error);
    } finally {
        loading.value = false;
    }
}

function goToDashboard(terminal) {
    router.push({ name: 'dashboardTerminal', params: { id: terminal.id } });
}

function openNew() {
    terminal.value = {
        name: '',
        mac: '',
        ssid: '',
        password: '',
        aparelho_id: null,
        setor_id: null
    };
    submitted.value = false;
    terminalDialog.value = true;
}

function editTerminal(t) {
    terminal.value = { ...t };
    submitted.value = false;
    editDialog.value = true;
}

async function saveTerminal() {
    submitted.value = true;
    if (isValidTerminal(terminal.value)) {
        try {
            await terminalService.create(terminal.value);
            toast.add({ severity: 'success', summary: 'Sucesso', detail: 'Terminal criado', life: 3000 });
            terminalDialog.value = false;
            terminal.value = {};
            await loadTerminais();
        } catch (error) {
            console.error('Erro ao criar terminal:', error);
        }
    }
}

async function updateTerminal() {
    submitted.value = true;
    if (isValidTerminal(terminal.value)) {
        try {
            await terminalService.update(terminal.value.id, terminal.value);
            toast.add({ severity: 'success', summary: 'Sucesso', detail: 'Terminal atualizado', life: 3000 });
            editDialog.value = false;
            terminal.value = {};
            await loadTerminais();
        } catch (error) {
            console.error('Erro ao atualizar terminal:', error);
        }
    }
}

function confirmDeleteTerminal(t) {
    terminal.value = t;
    deleteTerminalDialog.value = true;
}

async function deleteTerminal() {
    try {
        await terminalService.remove(terminal.value.id);
        toast.add({ severity: 'success', summary: 'Sucesso', detail: 'Terminal excluído', life: 3000 });
        deleteTerminalDialog.value = false;
        terminal.value = {};
        await loadTerminais();
    } catch (error) {
        console.error('Erro ao excluir terminal:', error);
    }
}

function confirmDeleteSelected() {
    deleteTerminaisDialog.value = true;
}

function isValidTerminal(data) {
    return data.name?.trim() && data.mac?.trim() && data.ssid?.trim() && (data.password || data.senha)?.trim() && data.aparelho_id && data.setor_id;
}

async function deleteSelectedTerminais() {
    try {
        for (let t of selectedTerminais.value) {
            await terminalService.remove(t.id);
        }
        toast.add({ severity: 'success', summary: 'Sucesso', detail: 'Terminais excluídos', life: 3000 });
        deleteTerminaisDialog.value = false;
        selectedTerminais.value = null;
        await loadTerminais();
    } catch (error) {
        console.error('Erro ao excluir selecionados:', error);
    }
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
                <Button label="Excluir" icon="pi pi-trash" severity="secondary" @click="confirmDeleteSelected"
                    :disabled="!selectedTerminais || !selectedTerminais.length" />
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

        <DataTable v-else ref="dt" v-model:selection="selectedTerminais" :value="terminais" dataKey="id"
            :paginator="true" :rows="10" :filters="filters"
            paginatorTemplate="FirstPageLink PrevPageLink PageLinks NextPageLink LastPageLink CurrentPageReport RowsPerPageDropdown"
            :rowsPerPageOptions="[5, 10, 25]"
            currentPageReportTemplate="Mostrando {first} a {last} de {totalRecords} terminais">
            <template #header>
                <div class="flex flex-wrap gap-2 items-center justify-between">
                    <h4 class="m-0">Gerenciar Terminais</h4>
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
            <Column field="aparelho_id" header="Aparelho" sortable>
                <template #body="slotProps">
                    {{ aparelhos.find((aparelho) => aparelho.id === slotProps.data.aparelho_id)?.name || '—' }}
                </template>
            </Column>
            <Column field="setor_id" header="Setor" sortable>
                <template #body="slotProps">
                    {{ setores.find((s) => s.id === slotProps.data.setor_id)?.name || '—' }}
                </template>
            </Column>
            <Column field="mac" header="MAC" sortable />
            <Column field="ssid" header="Wifi" sortable />
            <Column field="password" header="Senha" sortable />
            <Column :exportable="false" style="min-width: 12rem">
                <template #body="slotProps">
                    <div class="flex gap-2">
                        <Button icon="pi pi-eye" outlined rounded severity="info"
                            @click="goToDashboard(slotProps.data)" />
                        <Button icon="pi pi-pencil" outlined rounded @click="editTerminal(slotProps.data)" />
                        <Button icon="pi pi-trash" outlined rounded severity="danger"
                            @click="confirmDeleteTerminal(slotProps.data)" />
                    </div>
                </template>
            </Column>
        </DataTable>
    </div>

    <!-- Dialog: Novo -->
    <Dialog v-model:visible="terminalDialog" :style="{ width: '450px' }" header="Novo Terminal" :modal="true">
        <div class="flex flex-col gap-4">
            <div>
                <label class="block font-bold mb-2">Nome</label>
                <InputText v-model.trim="terminal.name" required autofocus :invalid="submitted && !terminal.name" />
                <small v-if="submitted && !terminal.name" class="text-red-500">Nome é obrigatório.</small>
            </div>
            <div>
                <label class="block font-bold mb-2">Aparelho Conectado</label>
                <Dropdown v-model="terminal.aparelho_id" :options="aparelhos" optionLabel="name" optionValue="id"
                    placeholder="Selecione um aparelho" />
                <small v-if="submitted && !terminal.aparelho_id" class="text-red-500">Aparelho é obrigatório.</small>
            </div>
            <div>
                <label class="block font-bold mb-2">Setor</label>
                <Dropdown v-model="terminal.setor_id" :options="setores" optionLabel="name" optionValue="id"
                    placeholder="Selecione um setor" />
            </div>
            <div>
                <label class="block font-bold mb-2">MAC</label>
                <InputText v-model.trim="terminal.mac" required autofocus :invalid="submitted && !terminal.mac" />
                <small v-if="submitted && !terminal.mac" class="text-red-500">MAC é obrigatório.</small>
            </div>
            <div>
                <label class="block font-bold mb-2">Wifi</label>
                <InputText v-model.trim="terminal.ssid" required autofocus :invalid="submitted && !terminal.ssid" />
                <small v-if="submitted && !terminal.ssid" class="text-red-500">Wifi é obrigatório.</small>
            </div>
            <div>
                <label class="block font-bold mb-2">Senha</label>
                <InputText v-model.trim="terminal.password" required autofocus :invalid="submitted && !terminal.password" />
                <small v-if="submitted && !terminal.password" class="text-red-500">Senha é obrigatório.</small>
            </div>
        </div>
        <template #footer>
            <Button label="Cancelar" icon="pi pi-times" text @click="terminalDialog = false" />
            <Button label="Salvar" icon="pi pi-check" @click="saveTerminal" />
        </template>
    </Dialog>

    <!-- Dialog: Editar -->
    <Dialog v-model:visible="editDialog" :style="{ width: '450px' }" header="Editar Terminal" :modal="true">
        <div class="flex flex-col gap-4">
            <div>
                <label class="block font-bold mb-2">Nome</label>
                <InputText v-model.trim="terminal.name" required autofocus :invalid="submitted && !terminal.name" />
                <small v-if="submitted && !terminal.name" class="text-red-500">Nome é obrigatório.</small>
            </div>
            <div>
                <label class="block font-bold mb-2">Aparelho Conectado</label>
                <Dropdown v-model="terminal.aparelho_id" :options="aparelhos" optionLabel="name" optionValue="id"
                    placeholder="Selecione um aparelho" />
                <small v-if="submitted && !terminal.aparelho_id" class="text-red-500">Aparelho é obrigatório.</small>
            </div>
            <div>
                <label class="block font-bold mb-2">Setor</label>
                <Dropdown v-model="terminal.setor_id" :options="setores" optionLabel="name" optionValue="id"
                    placeholder="Selecione um setor" />
            </div>
            <div>
                <label class="block font-bold mb-2">MAC</label>
                <InputText v-model.trim="terminal.mac" required autofocus :invalid="submitted && !terminal.mac" />
                <small v-if="submitted && !terminal.mac" class="text-red-500">MAC é obrigatório.</small>
            </div>
            <div>
                <label class="block font-bold mb-2">Wifi</label>
                <InputText v-model.trim="terminal.ssid" required autofocus :invalid="submitted && !terminal.ssid" />
                <small v-if="submitted && !terminal.ssid" class="text-red-500">Wifi é obrigatório.</small>
            </div>
            <div>
                <label class="block font-bold mb-2">Senha</label>
                <InputText v-model.trim="terminal.password" required autofocus :invalid="submitted && !terminal.password" />
                <small v-if="submitted && !terminal.password" class="text-red-500">Senha é obrigatório.</small>
            </div>
        </div>
        <template #footer>
            <Button label="Cancelar" icon="pi pi-times" text @click="editDialog = false" />
            <Button label="Salvar" icon="pi pi-check" @click="updateTerminal" />
        </template>
    </Dialog>

    <!-- Dialog: Excluir -->
    <Dialog v-model:visible="deleteTerminalDialog" :style="{ width: '450px' }" header="Confirmação" :modal="true">
        <div class="flex items-center gap-4">
            <i class="pi pi-exclamation-triangle text-3xl text-yellow-500" />
            <span v-if="terminal">Deseja excluir o terminal <b>{{ terminal.name }}</b>?</span>
        </div>
        <template #footer>
            <Button label="Não" icon="pi pi-times" text @click="deleteTerminalDialog = false" />
            <Button label="Sim" icon="pi pi-check" severity="danger" @click="deleteTerminal" />
        </template>
    </Dialog>

    <!-- Dialog: Excluir Selecionados -->
    <Dialog v-model:visible="deleteTerminaisDialog" :style="{ width: '450px' }" header="Confirmação" :modal="true">
        <div class="flex items-center gap-4">
            <i class="pi pi-exclamation-triangle text-3xl text-yellow-500" />
            <span>Deseja excluir os terminais selecionados?</span>
        </div>
        <template #footer>
            <Button label="Não" icon="pi pi-times" text @click="deleteTerminaisDialog = false" />
            <Button label="Sim" icon="pi pi-check" severity="danger" @click="deleteSelectedTerminais" />
        </template>
    </Dialog>
</template>
