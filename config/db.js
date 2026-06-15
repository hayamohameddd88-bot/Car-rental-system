const sql = require('mssql');

const config = {
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    server: process.env.DB_HOST,
    // port: parseInt(process.env.DB_PORT) || 1433,
    database: process.env.DB_NAME,
    options: { 
        instanceName:'',
        encrypt: true,
        trustServerCertificate: true,
    },
    pool: {
        max: 10,
        min: 0,
        idleTimeoutMillis: 30000,
    },
};

let pool = null;

async function getPool() {
    if (!pool) {
        try {
            pool = await sql.connect(config);
            console.log('Connected to SQL Server');
        } catch (err) {
            console.error('Database connection failed:', err);
            throw err;
        }
    }
    return pool;
}

async function query(queryString, params = {}) {
    const pool = await getPool();
    const request = pool.request();

    // Add parameters
    Object.keys(params).forEach(key => {
        const param = params[key];
        request.input(key, param.type || sql.NVarChar, param.value);
    });

    return await request.query(queryString);
}

module.exports = { sql, query, getPool };