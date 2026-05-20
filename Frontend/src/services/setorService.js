import api from './api';

const normalizeSetor = (setor) => ({
    ...setor,
    name: setor.name ?? setor.name ?? '',
});

const normalizeResponse = (response) => {
    if (Array.isArray(response.data)) {
        response.data = response.data.map(normalizeSetor);
    } else if (response.data) {
        response.data = normalizeSetor(response.data);
    }

    return response;
};

const toLaravelPayload = (data) => ({
    name: data.name ?? data.name
});

export default {
    async getAll() {
        return normalizeResponse(await api.get('/setores'));
    },
    async get(id) {
        const response = await this.getAll();
        response.data = response.data.find((setor) => setor.id === id);
        return response;
    },
    create(data) {
        return api.post('/setores', toLaravelPayload(data)).then(normalizeResponse);
    },
    update(id, data) {
        return api.put(`/setores/${id}`, toLaravelPayload(data)).then(normalizeResponse);
    },
    remove(id) {
        return api.delete(`/setores/${id}`);
    }
};
