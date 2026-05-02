import express from 'express';
import cors from 'cors';
import path from 'path';
import fs from 'fs';
import Database from 'better-sqlite3';
import crypto from 'crypto';
import { fileURLToPath } from 'url';

import AdminJS from 'adminjs';
import AdminJSExpress from '@adminjs/express';
import session from 'express-session';
import { adminOptions, componentLoader } from './admin_config.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const PORT = process.env.PORT || 3000;

// Setup AdminJS
const admin = new AdminJS({ ...adminOptions, componentLoader });
const adminRouter = AdminJSExpress.buildRouter(admin);

app.use(cors());
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

// Serve static files for uploaded images
app.use('/uploads', express.static(path.join(__dirname, '../public/uploads')));

// AdminJS requires session
app.use(session({
    secret: 'phone-recycle-secret-2026',
    resave: false,
    saveUninitialized: true,
    cookie: { httpOnly: true }
}));

// Mount AdminJS Router
app.use(admin.options.rootPath, adminRouter);

// -----------------------------------------------------------------------------
// Database Setup
// -----------------------------------------------------------------------------
const dbDir = path.join(__dirname, '../db');
const userMessageDb = new Database(path.join(dbDir, 'user_message.db'));

// Expose PRAGMA journal_mode = WAL for better concurrency between API reads/writes
userMessageDb.pragma('journal_mode = WAL');

// -----------------------------------------------------------------------------
// CLIENT API ROUTES
// -----------------------------------------------------------------------------

// 1. Version Check
app.get('/api/versions', (req, res) => {
    try {
        const stmt = userMessageDb.prepare('SELECT database_name, version_number FROM database_versions');
        const versions = stmt.all();
        res.json({ success: true, versions });
    } catch (error) {
        console.error('Error fetching versions:', error);
        res.status(500).json({ success: false, error: 'Internal server error' });
    }
});

// 2. Database File Download (Full Sync)
app.get('/api/download/:filename', (req, res) => {
    const filename = req.params.filename;
    
    // Security check to prevent path traversal
    if (!filename.match(/^[a-zA-Z0-9_-]+\.db$/)) {
        return res.status(400).json({ success: false, error: 'Invalid filename' });
    }
    
    const filePath = path.join(dbDir, filename);
    
    if (fs.existsSync(filePath)) {
        res.download(filePath);
    } else {
        res.status(404).json({ success: false, error: 'File not found' });
    }
});

// 3. Submit Shipping Order
app.post('/api/orders', (req, res) => {
    const { senderName, phoneNumber, courierCompany, trackingNumber, deviceDetails } = req.body;
    
    try {
        const id = crypto.randomUUID();
        const stmt = userMessageDb.prepare(`
            INSERT INTO shipping_orders (id, sender_name, phone_number, courier_company, tracking_number, description_json, shipping_time)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        `);
        
        // Wrap deviceDetails into JSON if it isn't already formatted properly
        const descriptionJson = JSON.stringify({ details: deviceDetails });
        
        stmt.run(id, senderName, phoneNumber, courierCompany, trackingNumber, descriptionJson, new Date().toISOString());
        res.json({ success: true, orderId: id });
    } catch (error) {
        console.error('Error saving order:', error);
        res.status(500).json({ success: false, error: 'Failed to save order' });
    }
});

// 4. Customer Service Chat Polling
app.get('/api/chat', (req, res) => {
    const { userId, since } = req.query;
    if (!userId) return res.status(400).json({ success: false, error: 'userId is required' });

    try {
        let stmt;
        if (since) {
            stmt = userMessageDb.prepare(`
                SELECT * FROM customer_service_chat 
                WHERE (sender_id = ? OR recipient_id = ?) AND send_time > ? 
                ORDER BY send_time ASC
            `);
            res.json({ success: true, messages: stmt.all(userId, userId, since) });
        } else {
            stmt = userMessageDb.prepare(`
                SELECT * FROM customer_service_chat 
                WHERE sender_id = ? OR recipient_id = ? 
                ORDER BY send_time ASC LIMIT 50
            `);
            res.json({ success: true, messages: stmt.all(userId, userId) });
        }
    } catch (error) {
        console.error('Error fetching chat:', error);
        res.status(500).json({ success: false, error: 'Failed to fetch messages' });
    }
});

app.post('/api/chat', (req, res) => {
    const { senderId, recipientId, messageType, content } = req.body;
    if (!senderId || !content) return res.status(400).json({ success: false, error: 'senderId and content are required' });

    try {
        const id = crypto.randomUUID();
        const stmt = userMessageDb.prepare(`
            INSERT INTO customer_service_chat (id, sender_id, recipient_id, message_type, content)
            VALUES (?, ?, ?, ?, ?)
        `);
        stmt.run(id, senderId, recipientId || 'admin', messageType || 'text', content);
        res.json({ success: true, messageId: id });
    } catch (error) {
        console.error('Error sending message:', error);
        res.status(500).json({ success: false, error: 'Failed to send message' });
    }
});

// Root fallback
app.get('/', (req, res) => {
    res.redirect('/admin');
});

app.listen(PORT, () => {
    console.log(`🚀 Server running on http://localhost:${PORT}`);
    console.log(`🛠️  Admin Interface available at http://localhost:${PORT}/admin`);
});
