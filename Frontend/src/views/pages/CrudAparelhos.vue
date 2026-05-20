<script setup>
import aparelhoService from '@/services/aparelhoService';
import setorService from '@/services/setorService';
import { FilterMatchMode } from '@primevue/core/api';
import { useToast } from 'primevue/usetoast';
import { onMounted, ref } from 'vue';

const aparelhos = ref([]);
const setores = ref([]);
const aparelho = ref({});
const selectedAparelhos = ref();
const toast = useToast();
const dt = ref();

const loading = ref(true);
const aparelhoDialog = ref(false);
const editDialog = ref(false);
const deleteAparelhoDialog = ref(false);
const deleteAparelhosDialog = ref(false);
const submitted = ref(false);

const filters = ref({
    global: { value: null, matchMode: FilterMatchMode.CONTAINS }
});

onMounted(async () => {
    await loadAparelhos();
});

async function loadAparelhos() {
    try {
        loading.value = true;
        const [{ data: aparelhosData }, { data: setoresData }] = await Promise.all([
            aparelhoService.getAll(),
            setorService.getAll()
        ]);

        aparelhos.value = aparelhosData;
        setores.value = setoresData;
    } catch (error) {
        toast.add({ severity: 'error', summary: 'Erro', detail: 'Falha ao carregar aparelhos.', life: 3000 });
    } finally {
        loading.value = false;
    }
}

function openNew() {
    aparelho.value = {
        name: '',
        power: null,
        voltage: null,
        marca: '',
        setor_id: null
    };
    submitted.value = false;
    aparelhoDialog.value = true;
}

function editAparelho(data) {
    aparelho.value = {
        ...data,
        power: Number(data.power),
        voltage: Number(data.voltage)
    };
    submitted.value = false;
    editDialog.value = true;
}

function hideDialog() {
    aparelhoDialog.value = false;
    editDialog.value = false;
    submitted.value = false;
}

function isValidAparelho(data) {
    return data.name?.trim() && data.marca?.trim() && data.power !== null && data.power !== undefined && data.voltage !== null && data.voltage !== undefined && data.setor_id;
}

async function saveAparelho() {
    submitted.value = true;

    if (isValidAparelho(aparelho.value)) {
        try {
            await aparelhoService.create(aparelho.value);
            toast.add({ severity: 'success', summary: 'Sucesso', detail: 'Aparelho criado', life: 3000 });
            aparelhoDialog.value = false;
            aparelho.value = {};
            await loadAparelhos();
        } catch (error) {
            toast.add({ severity: 'error', summary: 'Erro', detail: 'Falha ao criar aparelho.', life: 3000 });
        }
    }
}

async function updateAparelho() {
    submitted.value = true;

    if (isValidAparelho(aparelho.value)) {
        try {
            await aparelhoService.update(aparelho.value.id, aparelho.value);
            toast.add({ severity: 'success', summary: 'Sucesso', detail: 'Aparelho atualizado', life: 3000 });
            editDialog.value = false;
            aparelho.value = {};
            await loadAparelhos();
        } catch (error) {
            toast.add({ severity: 'error', summary: 'Erro', detail: 'Falha ao atualizar aparelho.', life: 3000 });
        }
    }
}

function confirmDeleteAparelho(data) {
    aparelho.value = data;
    deleteAparelhoDialog.value = true;
}

async function deleteAparelho() {
    try {
        await aparelhoService.remove(aparelho.value.id);
        toast.add({ severity: 'success', summary: 'Sucesso', detail: 'Aparelho excluído', life: 3000 });
        deleteAparelhoDialog.value = false;
        aparelho.value = {};
        await loadAparelhos();
    } catch (error) {
        toast.add({ severity: 'error', summary: 'Erro', detail: 'Falha ao excluir aparelho.', life: 3000 });
    }
}

function confirmDeleteSelected() {
    deleteAparelhosDialog.value = true;
}

async function deleteSelectedAparelhos() {
    try {
        for (const item of selectedAparelhos.value) {
            await aparelhoService.remove(item.id);
        }

        toast.add({ severity: 'success', summary: 'Sucesso', detail: 'Aparelhos excluídos', life: 3000 });
        deleteAparelhosDialog.value = false;
        selectedAparelhos.value = null;
        await loadAparelhos();
    } catch (error) {
        toast.add({ severity: 'error', summary: 'Erro', detail: 'Falha ao excluir aparelhos.', life: 3000 });
    }
}

function getSetorName(setorId) {
    return setores.value.find((setor) => setor.id === setorId)?.name || '—';
}

function formatDecimal(value) {
    const numberValue = Number(value);
    return Number.isFinite(numberValue) ? numberValue.toFixed(2) : '—';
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
                <Button label="Excluir" icon="pi pi-trash" severity="secondary" @click="confirmDeleteSelected" :disabled="!selectedAparelhos || !selectedAparelhos.length" />
            </template>
            <template #end>
                <Button label="Exportar" icon="pi pi-upload" severity="secondary" @click="exportCSV($event)" />
            </template>
        </Toolbar>

        <div v-if="loading" class="space-y-3">
            <div v-for="n in 10" :key="n" class="flex gap-4 items-center">
                <Skeleton class="w-8 h-8 rounded" />
                <Skeleton class="flex-1 h-6" />
                <Skeleton class="w-32 h-6" />
                <Skeleton class="w-32 h-6" />
                <Skeleton class="w-32 h-6" />
                <Skeleton class="w-24 h-8 rounded" />
            </div>
        </div>

        <DataTable
            v-else
            ref="dt"
            v-model:selection="selectedAparelhos"
            :value="aparelhos"
            dataKey="id"
            :paginator="true"
            :rows="10"
            :filters="filters"
            paginatorTemplate="FirstPageLink PrevPageLink PageLinks NextPageLink LastPageLink CurrentPageReport RowsPerPageDropdown"
            :rowsPerPageOptions="[5, 10, 25]"
            currentPageReportTemplate="Mostrando {first} a {last} de {totalRecords} aparelhos"
        >
            <template #header>
                <div class="flex flex-wrap gap-2 items-center justify-between">
                    <h4 class="m-0">Gerenciar Aparelhos</h4>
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
            <Column field="marca" header="Marca" sortable />
            <Column field="setor_id" header="Setor" sortable>
                <template #body="slotProps">
                    {{ getSetorName(slotProps.data.setor_id) }}
                </template>
            </Column>
            <Column field="power" header="Potência (W)" sortable>
                <template #body="slotProps">
                    {{ formatDecimal(slotProps.data.power) }}
                </template>
            </Column>
            <Column field="voltage" header="Tensão (V)" sortable>
                <template #body="slotProps">
                    {{ formatDecimal(slotProps.data.voltage) }}
                </template>
            </Column>
            <Column :exportable="false" style="min-width: 12rem">
                <template #body="slotProps">
                    <div class="flex gap-2">
                        <Button icon="pi pi-pencil" outlined rounded @click="editAparelho(slotProps.data)" />
                        <Button icon="pi pi-trash" outlined rounded severity="danger" @click="confirmDeleteAparelho(slotProps.data)" />
                    </div>
                </template>
            </Column>
        </DataTable>

        <Dialog v-model:visible="aparelhoDialog" :style="{ width: '450px' }" header="Novo Aparelho" :modal="true">
            <div class="flex flex-col gap-4">
                <div>
                    <label class="block font-bold mb-2">Nome</label>
                    <InputText v-model.trim="aparelho.name" required autofocus :invalid="submitted && !aparelho.name" />
                    <small v-if="submitted && !aparelho.name" class="text-red-500">Nome é obrigatório.</small>
                </div>
                <div>
                    <label class="block font-bold mb-2">Marca</label>
                    <InputText v-model.trim="aparelho.marca" required :invalid="submitted && !aparelho.marca" />
                    <small v-if="submitted && !aparelho.marca" class="text-red-500">Marca é obrigatória.</small>
                </div>
                <div>
                    <label class="block font-bold mb-2">Setor</label>
                    <Dropdown v-model="aparelho.setor_id" :options="setores" optionLabel="name" optionValue="id" placeholder="Selecione um setor" :invalid="submitted && !aparelho.setor_id" />
                    <small v-if="submitted && !aparelho.setor_id" class="text-red-500">Setor é obrigatório.</small>
                </div>
                <div>
                    <label class="block font-bold mb-2">Potência (W)</label>
                    <InputNumber v-model="aparelho.power" inputId="power" :minFractionDigits="2" :maxFractionDigits="2" :min="0" fluid :invalid="submitted && (aparelho.power === null || aparelho.power === undefined)" />
                    <small v-if="submitted && (aparelho.power === null || aparelho.power === undefined)" class="text-red-500">Potência é obrigatória.</small>
                </div>
                <div>
                    <label class="block font-bold mb-2">Tensão (V)</label>
                    <InputNumber v-model="aparelho.voltage" inputId="voltage" :minFractionDigits="2" :maxFractionDigits="2" :min="0" fluid :invalid="submitted && (aparelho.voltage === null || aparelho.voltage === undefined)" />
                    <small v-if="submitted && (aparelho.voltage === null || aparelho.voltage === undefined)" class="text-red-500">Tensão é obrigatória.</small>
                </div>
            </div>
            <template #footer>
                <Button label="Cancelar" icon="pi pi-times" text @click="hideDialog" />
                <Button label="Salvar" icon="pi pi-check" @click="saveAparelho" />
            </template>
        </Dialog>

        <Dialog v-model:visible="editDialog" :style="{ width: '450px' }" header="Editar Aparelho" :modal="true">
            <div class="flex flex-col gap-4">
                <div>
                    <label class="block font-bold mb-2">Nome</label>
                    <InputText v-model.trim="aparelho.name" required autofocus :invalid="submitted && !aparelho.name" />
                    <small v-if="submitted && !aparelho.name" class="text-red-500">Nome é obrigatório.</small>
                </div>
                <div>
                    <label class="block font-bold mb-2">Marca</label>
                    <InputText v-model.trim="aparelho.marca" required :invalid="submitted && !aparelho.marca" />
                    <small v-if="submitted && !aparelho.marca" class="text-red-500">Marca é obrigatória.</small>
                </div>
                <div>
                    <label class="block font-bold mb-2">Setor</label>
                    <Dropdown v-model="aparelho.setor_id" :options="setores" optionLabel="name" optionValue="id" placeholder="Selecione um setor" :invalid="submitted && !aparelho.setor_id" />
                    <small v-if="submitted && !aparelho.setor_id" class="text-red-500">Setor é obrigatório.</small>
                </div>
                <div>
                    <label class="block font-bold mb-2">Potência (W)</label>
                    <InputNumber v-model="aparelho.power" inputId="edit_power" :minFractionDigits="2" :maxFractionDigits="2" :min="0" fluid :invalid="submitted && (aparelho.power === null || aparelho.power === undefined)" />
                    <small v-if="submitted && (aparelho.power === null || aparelho.power === undefined)" class="text-red-500">Potência é obrigatória.</small>
                </div>
                <div>
                    <label class="block font-bold mb-2">Tensão (V)</label>
                    <InputNumber v-model="aparelho.voltage" inputId="edit_voltage" :minFractionDigits="2" :maxFractionDigits="2" :min="0" fluid :invalid="submitted && (aparelho.voltage === null || aparelho.voltage === undefined)" />
                    <small v-if="submitted && (aparelho.voltage === null || aparelho.voltage === undefined)" class="text-red-500">Tensão é obrigatória.</small>
                </div>
            </div>
            <template #footer>
                <Button label="Cancelar" icon="pi pi-times" text @click="hideDialog" />
                <Button label="Salvar" icon="pi pi-check" @click="updateAparelho" />
            </template>
        </Dialog>

        <Dialog v-model:visible="deleteAparelhoDialog" :style="{ width: '450px' }" header="Confirmação" :modal="true">
            <div class="flex items-center gap-4">
                <i class="pi pi-exclamation-triangle text-3xl text-yellow-500" />
                <span>Deseja excluir o aparelho <b>{{ aparelho.name }}</b>?</span>
            </div>
            <template #footer>
                <Button label="Não" icon="pi pi-times" text @click="deleteAparelhoDialog = false" />
                <Button label="Sim" icon="pi pi-check" severity="danger" @click="deleteAparelho" />
            </template>
        </Dialog>

        <Dialog v-model:visible="deleteAparelhosDialog" :style="{ width: '450px' }" header="Confirmação" :modal="true">
            <div class="flex items-center gap-4">
                <i class="pi pi-exclamation-triangle text-3xl text-yellow-500" />
                <span>Deseja excluir os aparelhos selecionados?</span>
            </div>
            <template #footer>
                <Button label="Não" icon="pi pi-times" text @click="deleteAparelhosDialog = false" />
                <Button label="Sim" icon="pi pi-check" severity="danger" @click="deleteSelectedAparelhos" />
            </template>
        </Dialog>
    </div>
</template>
