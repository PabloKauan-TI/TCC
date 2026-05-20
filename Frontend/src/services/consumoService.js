import api from './api';
import terminalService from './terminalService';

function parseCsvLine(line) {
    const values = [];
    let current = '';
    let insideQuotes = false;

    for (let i = 0; i < line.length; i += 1) {
        const char = line[i];
        const next = line[i + 1];

        if (char === '"' && next === '"') {
            current += '"';
            i += 1;
        } else if (char === '"') {
            insideQuotes = !insideQuotes;
        } else if (char === ',' && !insideQuotes) {
            values.push(current);
            current = '';
        } else {
            current += char;
        }
    }

    values.push(current);
    return values;
}

function parseDataset(csv) {
    const lines = csv.replace(/^\uFEFF/, '').trim().split(/\r?\n/);
    const headers = parseCsvLine(lines.shift() || '');

    return lines.filter(Boolean).map((line) => {
        const values = parseCsvLine(line);
        const row = headers.reduce((acc, header, index) => {
            acc[header] = values[index];
            return acc;
        }, {});

        const consumo = Number(row.energy || 0);

        return {
            ...row,
            id: Number(row.id),
            aparelho_id: Number(row.aparelho_id),
            data: row.data,
            consumo,
            energy: consumo,
            power: Number(row.power || 0),
            voltage: Number(row.voltage || 0),
            current: Number(row.current || 0),
            frequency: Number(row.frequency || 0),
            pf: Number(row.pf || 0)
        };
    });
}

function flattenConsumoSetor(data) {
    return (data.aparelhos || []).flatMap((aparelho) =>
        (aparelho.dias || []).flatMap((dia) =>
            (dia.horas || []).map((hora) => ({
                aparelho_id: aparelho.aparelho_id,
                aparelho: aparelho.aparelho,
                data: `${dia.data} ${String(hora.hora).padStart(2, '0')}:00:00`,
                consumo: Number(hora.consumo || 0),
                power: Number(hora.potencia_media || 0),
                leituras: hora.leituras,
                setor_id: data.setor_id
            }))
        )
    );
}

export default {
    async getAll(params = {}) {
        const response = await api.get('/dado/dataset', {
            params,
            responseType: 'text'
        });

        response.data = parseDataset(response.data);
        return response;
    },
    async getByTerminal(terminalId, params = {}) {
        const [terminalResponse, datasetResponse] = await Promise.all([terminalService.get(terminalId), this.getAll(params)]);
        const terminal = terminalResponse.data;

        datasetResponse.data = datasetResponse.data.filter((row) => row.mac === terminal.mac || row.terminal === terminal.name);
        return datasetResponse;
    },
    async getBySetor(setorId, params = {}) {
        const response = await api.get('/dado/consumo-setor', {
            params: {
                setor_id: setorId,
                ...params
            }
        });

        response.data = flattenConsumoSetor(response.data);
        return response;
    },
    downloadDataset(params = {}) {
        return api.get('/dado/dataset', {
            params,
            responseType: 'blob'
        });
    }
};
