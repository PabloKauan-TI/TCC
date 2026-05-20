import api from './api';

export default {
    getAll() {
        return api.get('/users');
    },
    get() {
        return api.get('/users');
    },
    create(data) {
        return api.post('/users', data);
    },
    update(data) {
        return api.put('/users', data);
    },
    login(data) {
        return api.post('/login', data);
    },
    logout() {
        return api.get('/users/logout');
    }
};
