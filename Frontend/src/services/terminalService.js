import api from './api';

const normalizeTerminal = (terminal) => ({
    ...terminal,
    password: terminal.password ?? terminal.senha ?? '',
    senha: terminal.senha ?? terminal.password ?? '',
    sector_id: terminal.sector_id ?? terminal.setor_id
});

const normalizeResponse = (response) => {
    const payload = response.data?.terminals ?? response.data;
    response.data = Array.isArray(payload) ? payload.map(normalizeTerminal) : normalizeTerminal(payload);
    return response;
};

const toLaravelPayload = (data) => ({
    name: data.name,
    mac: data.mac,
    ssid: data.ssid,
    password: data.password ?? data.senha,
    aparelho_id: data.aparelho_id,
    setor_id: data.setor_id
});

export default {
    getAll() {
        return api.get('/terminals').then(normalizeResponse);
    },
    get(id) {
        return api.get(`/terminals/${id}`).then(normalizeResponse);
    },
    create(data) {
        return api.post('/terminals', toLaravelPayload(data)).then(normalizeResponse);
    },
    update(id, data) {
        return api.put(`/terminals/${id}`, toLaravelPayload(data)).then(normalizeResponse);
    },
    remove(id) {
        return api.delete(`/terminals/${id}`);
    }
};
