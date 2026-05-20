import api from './api';

const toDecimal = (value) => Number(value).toFixed(2);

const normalizeAparelho = (aparelho) => ({
    ...aparelho,
    power: aparelho.power !== null && aparelho.power !== undefined ? Number(aparelho.power) : null,
    voltage: aparelho.voltage !== null && aparelho.voltage !== undefined ? Number(aparelho.voltage) : null
});

const normalizeResponse = (response) => {
    if (Array.isArray(response.data)) {
        response.data = response.data.map(normalizeAparelho);
    } else if (response.data) {
        response.data = normalizeAparelho(response.data);
    }

    return response;
};

const toLaravelPayload = (data) => ({
    name: data.name,
    power: toDecimal(data.power),
    voltage: toDecimal(data.voltage),
    marca: data.marca,
    setor_id: data.setor_id
});

export default {
    getAll() {
        return api.get('/aparelhos').then(normalizeResponse);
    },
    get(id) {
        return api.get(`/aparelhos/${id}`).then(normalizeResponse);
    },
    create(data) {
        return api.post('/aparelhos', toLaravelPayload(data)).then(normalizeResponse);
    },
    update(id, data) {
        return api.put(`/aparelhos/${id}`, toLaravelPayload(data)).then(normalizeResponse);
    },
    remove(id) {
        return api.delete(`/aparelhos/${id}`);
    }
};
