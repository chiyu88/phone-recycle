import AdminJS from 'adminjs';
import AdminJSExpress from '@adminjs/express';
import AdminJSSequelize from '@adminjs/sequelize';
import { Sequelize, DataTypes } from 'sequelize';
import path from 'path';
import fs from 'fs';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

AdminJS.registerAdapter(AdminJSSequelize);

const dbDir = path.join(__dirname, '../db');

// 1. Setup Sequelize instances for each DB
const recyclingDb = new Sequelize({
  dialect: 'sqlite',
  storage: path.join(dbDir, 'recycling_v1.db'),
  logging: false,
});

const displayDb = new Sequelize({
  dialect: 'sqlite',
  storage: path.join(dbDir, 'display_v1.db'),
  logging: false,
});

const userMessageDb = new Sequelize({
  dialect: 'sqlite',
  storage: path.join(dbDir, 'user_message.db'),
  logging: false,
});

// 2. Define Models for AdminJS
const Brand = recyclingDb.define('Brand', {
  id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  logo_url: DataTypes.STRING,
  name_en: DataTypes.STRING,
  name_fr: DataTypes.STRING,
  name_zh: DataTypes.STRING,
  sort_number: DataTypes.INTEGER,
}, { tableName: 'brands', timestamps: false });

const PhoneDetail = recyclingDb.define('PhoneDetail', {
  id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  brand_id: DataTypes.INTEGER,
  model_name: DataTypes.STRING,
  preview_image_url: DataTypes.STRING,
  recycling_quotation: DataTypes.TEXT,
  sort_number: DataTypes.INTEGER,
}, { tableName: 'phone_details', timestamps: false });

const Banner = displayDb.define('Banner', {
  id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  language_code: DataTypes.STRING,
  title: DataTypes.STRING,
  image_base64: DataTypes.TEXT,
  sort_number: DataTypes.INTEGER,
}, { tableName: 'banners', timestamps: false });

const Bulletin = displayDb.define('Bulletin', {
  id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  language_code: DataTypes.STRING,
  content: DataTypes.TEXT,
  sort_number: DataTypes.INTEGER,
}, { tableName: 'bulletins', timestamps: false });

const CompanyInfo = displayDb.define('CompanyInfo', {
  id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  language_code: DataTypes.STRING,
  contact_phone: DataTypes.STRING,
  im_account_id: DataTypes.STRING,
  address: DataTypes.TEXT,
}, { tableName: 'company_info', timestamps: false });

const ShippingOrder = userMessageDb.define('ShippingOrder', {
  id: { type: DataTypes.STRING, primaryKey: true },
  sender_name: DataTypes.STRING,
  phone_number: DataTypes.STRING,
  courier_company: DataTypes.STRING,
  tracking_number: DataTypes.STRING,
  description_json: DataTypes.TEXT,
  creation_time: DataTypes.DATE,
}, { tableName: 'shipping_orders', timestamps: false });

const DbVersion = userMessageDb.define('DbVersion', {
  id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  database_name: { type: DataTypes.STRING, unique: true },
  version_number: DataTypes.INTEGER,
  updated_at: DataTypes.DATE,
}, { tableName: 'database_versions', timestamps: false });

// 3. Custom Action: Publish Updates
const publishAction = {
  actionType: 'resource',
  icon: 'Upload',
  handler: async (request, response, context) => {
    const { resource } = context;
    try {
      const dbName = resource.id() === 'Brand' || resource.id() === 'PhoneDetail' ? 'recycling' : 'display';
      const versionRecord = await DbVersion.findOne({ where: { database_name: dbName } });
      
      if (versionRecord) {
        const oldVersion = versionRecord.version_number;
        const newVersion = oldVersion + 1;
        
        const sourceFile = path.join(dbDir, `${dbName}_v${oldVersion}.db`);
        const destFile = path.join(dbDir, `${dbName}_v${newVersion}.db`);
        
        if (fs.existsSync(sourceFile)) {
           fs.copyFileSync(sourceFile, destFile);
        }

        await versionRecord.update({ 
            version_number: newVersion,
            updated_at: new Date()
        });

        return {
          notice: {
            message: `Successfully published ${dbName} v${newVersion}. Clients will now be notified to update.`,
            type: 'success',
          },
          redirectUrl: '/admin/resources/DbVersion',
        };
      }
    } catch (e) {
      return {
        notice: { message: `Publish failed: ${e.message}`, type: 'error' },
      };
    }
  },
};

// 4. AdminJS Options
export const adminOptions = {
  resources: [
    { resource: Brand, options: { parent: { name: 'Recycling', icon: 'Settings' }, actions: { publish: publishAction } } },
    { resource: PhoneDetail, options: { parent: { name: 'Recycling' } } },
    { resource: Banner, options: { parent: { name: 'Content', icon: 'Image' }, actions: { publish: publishAction } } },
    { resource: Bulletin, options: { parent: { name: 'Content' } } },
    { resource: CompanyInfo, options: { parent: { name: 'Content' } } },
    { resource: ShippingOrder, options: { parent: { name: 'Users', icon: 'User' }, actions: { edit: { isVisible: false }, new: { isVisible: false } } } },
    { resource: DbVersion, options: { parent: { name: 'System', icon: 'Cpu' } } },
  ],
  branding: {
    companyName: 'RecycleHub Admin',
    theme: {
      colors: {
        primary100: '#176968',
      }
    }
  },
  rootPath: '/admin',
};
