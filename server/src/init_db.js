import Database from 'better-sqlite3';
import path from 'path';
import fs from 'fs';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const dbDir = path.join(__dirname, '../db');
if (!fs.existsSync(dbDir)) {
  fs.mkdirSync(dbDir, { recursive: true });
}

// Clean old files
['recycling_v1.db', 'display_v1.db', 'recycling.db', 'display.db', 'user_message.db'].forEach(file => {
    const f = path.join(dbDir, file);
    if (fs.existsSync(f)) fs.unlinkSync(f);
});


// 1. Mobile Phone Recycling Database
const recyclingDb = new Database(path.join(dbDir, 'recycling.db'));
recyclingDb.exec(`
  CREATE TABLE IF NOT EXISTS brands (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    logo_url TEXT,
    name_en TEXT,
    name_fr TEXT,
    name_zh TEXT,
    sort_number INTEGER
  );

  CREATE TABLE IF NOT EXISTS phone_details (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    brand_id INTEGER,
    model_name TEXT,
    preview_image_url TEXT,
    recycling_quotation TEXT, -- JSON string
    sort_number INTEGER,
    FOREIGN KEY (brand_id) REFERENCES brands(id)
  );
`);
console.log('✅ Mobile Phone Recycling Database initialized.');

// 2. App Display Content Database
const displayDb = new Database(path.join(dbDir, 'display.db'));
displayDb.exec(`
  CREATE TABLE IF NOT EXISTS banners (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    language_code TEXT CHECK(language_code IN ('en', 'zh', 'fr')),
    title TEXT,
    image_base64 TEXT,
    sort_number INTEGER
  );

  CREATE TABLE IF NOT EXISTS company_info (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    language_code TEXT CHECK(language_code IN ('en', 'zh', 'fr')),
    contact_phone TEXT,
    im_account_id TEXT,
    address TEXT
  );

  CREATE TABLE IF NOT EXISTS bulletins (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    language_code TEXT CHECK(language_code IN ('en', 'zh', 'fr')),
    content TEXT,
    sort_number INTEGER
  );

  CREATE TABLE IF NOT EXISTS recycling_guidelines (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    language_code TEXT CHECK(language_code IN ('en', 'zh', 'fr')),
    rich_text_content TEXT
  );
`);
console.log('✅ App Display Content Database initialized.');

// 3. User Message Database (Central server sync copy)
const userMessageDb = new Database(path.join(dbDir, 'user_message.db'));
userMessageDb.exec(`
  CREATE TABLE IF NOT EXISTS customer_service_chat (
    id TEXT PRIMARY KEY, -- Client generated UUID
    sender_id TEXT,
    recipient_id TEXT,
    message_type TEXT CHECK(message_type IN ('text', 'image')),
    content TEXT, -- Text or Base64 Image
    send_time DATETIME DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS shipping_orders (
    id TEXT PRIMARY KEY, -- Client generated UUID
    user_id TEXT,
    sender_name TEXT,
    phone_number TEXT,
    courier_company TEXT,
    tracking_number TEXT,
    description_json TEXT, -- JSON string of Text & Image Description
    shipping_time DATETIME,
    creation_time DATETIME DEFAULT CURRENT_TIMESTAMP
  );

  -- Track current versions of distributable databases
  CREATE TABLE IF NOT EXISTS database_versions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    database_name TEXT UNIQUE,
    version_number INTEGER,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
  );

  -- Insert initial version tracking records
  INSERT OR IGNORE INTO database_versions (database_name, version_number) VALUES ('recycling', 1);
  INSERT OR IGNORE INTO database_versions (database_name, version_number) VALUES ('display', 1);
`);
console.log('✅ User Message Database initialized.');

// --- Sample Data Insertion ---

console.log('Inserting sample data...');

// Brands
const insertBrand = recyclingDb.prepare('INSERT INTO brands (logo_url, name_en, name_fr, name_zh, sort_number) VALUES (?, ?, ?, ?, ?)');
const brands = [
  ['https://logo.clearbit.com/apple.com', 'Apple', 'Apple', '苹果', 1],
  ['https://logo.clearbit.com/samsung.com', 'Samsung', 'Samsung', '三星', 2],
  ['https://logo.clearbit.com/huawei.com', 'Huawei', 'Huawei', '华为', 3],
  ['https://logo.clearbit.com/xiaomi.com', 'Xiaomi', 'Xiaomi', '小米', 4],
  ['https://logo.clearbit.com/sony.com', 'Sony', 'Sony', '索尼', 5],
  ['https://logo.clearbit.com/dell.com', 'Dell', 'Dell', '戴尔', 6],
  ['https://logo.clearbit.com/hp.com', 'HP', 'HP', '惠普', 7],
  ['https://logo.clearbit.com/intel.com', 'Intel', 'Intel', '英特尔', 8]
];
brands.forEach(b => insertBrand.run(...b));

// Phone Details
const insertPhone = recyclingDb.prepare('INSERT INTO phone_details (brand_id, model_name, preview_image_url, recycling_quotation, sort_number) VALUES (?, ?, ?, ?, ?)');
// Sample quotes for Apple (brand_id 1)
insertPhone.run(1, 'iPhone 15 Pro', 'https://example.com/iphone15pro.png', JSON.stringify({ 'Grade A': '$1000', 'Grade B': '$800' }), 1);
insertPhone.run(1, 'iPhone 14', 'https://example.com/iphone14.png', JSON.stringify({ 'Grade A': '$700', 'Grade B': '$550' }), 2);
// Sample quotes for Samsung (brand_id 2)
insertPhone.run(2, 'Galaxy S24 Ultra', 'https://example.com/s24ultra.png', JSON.stringify({ 'Grade A': '$950', 'Grade B': '$750' }), 1);

// Banners
const insertBanner = displayDb.prepare('INSERT INTO banners (language_code, title, image_base64, sort_number) VALUES (?, ?, ?, ?)');
insertBanner.run('en', 'Scale Your ESG Goals with Precision', 'base64_placeholder_en', 1);
insertBanner.run('fr', 'Atteignez vos objectifs ESG avec précision', 'base64_placeholder_fr', 1);
insertBanner.run('zh', '精准实现您的 ESG 目标', 'base64_placeholder_zh', 1);

// Company Info
const insertCompany = displayDb.prepare('INSERT INTO company_info (language_code, contact_phone, im_account_id, address) VALUES (?, ?, ?, ?)');
insertCompany.run('en', '+1 (888) 555-0192', 'GRS_GLOBAL_RECYCLE', '452 Logistics Way, Suite 800, Silicon Valley, CA');
insertCompany.run('fr', '+1 (888) 555-0192', 'GRS_GLOBAL_RECYCLE', '452 Logistics Way, Bureau 800, Silicon Valley, CA');
insertCompany.run('zh', '+1 (888) 555-0192', 'GRS_GLOBAL_RECYCLE', '加州硅谷物流大道 452 号 800 室');

// Bulletins
const insertBulletin = displayDb.prepare('INSERT INTO bulletins (language_code, content, sort_number) VALUES (?, ?, ?)');
insertBulletin.run('en', 'MARKET ALERT: Aluminum Grade A prices increased by 4.2% today.', 1);
insertBulletin.run('fr', 'ALERTE MARCHÉ : Les prix de l\'aluminium de qualité A ont augmenté de 4,2 % aujourd\'hui.', 1);
insertBulletin.run('zh', '市场警报：A 级铝价格今日上涨 4.2%。', 1);

// Recycling Guidelines
const insertGuideline = displayDb.prepare('INSERT INTO recycling_guidelines (language_code, rich_text_content) VALUES (?, ?)');
insertGuideline.run('en', '<ul><li>All devices must be <strong>wiped of data</strong> before shipping.</li><li>Separate lithium batteries into <strong>fire-safe containers</strong>.</li><li>Ensure tracking numbers are visible on the exterior palette.</li></ul>');
insertGuideline.run('fr', '<ul><li>Tous les appareils doivent être <strong>effacés de leurs données</strong> avant l\'expédition.</li><li>Séparez les batteries au lithium dans des <strong>conteneurs ignifuges</strong>.</li><li>Assurez-vous que les numéros de suivi sont visibles sur la palette extérieure.</li></ul>');
insertGuideline.run('zh', '<ul><li>所有设备在发货前必须<strong>擦除数据</strong>。</li><li>将锂电池分开放在<strong>防火容器</strong>中。</li><li>确保物流单号在外部托盘上清晰可见。</li></ul>');

console.log('🎉 All databases successfully configured with sample data.');
