import axios from 'axios';

const appBaseUrl = import.meta.env.VITE_APP_BASE_URL || '/';
const normalizedAppBaseUrl = appBaseUrl.endsWith('/') ? appBaseUrl : `${appBaseUrl}/`;
const apiBaseUrl = import.meta.env.VITE_API_URL || `${normalizedAppBaseUrl}api`;
const csrfUrl = `${normalizedAppBaseUrl}sanctum/csrf-cookie`;

const api = axios.create({
    baseURL: apiBaseUrl,
    withCredentials: true,
    withXSRFToken: true,
    headers: {
        Accept: 'application/json'
    }
});

export const csrf = () => {
    return axios.get(csrfUrl, {
        withCredentials: true,
        withXSRFToken: true
    });
};

export default api;
