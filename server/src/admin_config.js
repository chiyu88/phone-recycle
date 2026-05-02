import AdminJS, { ComponentLoader } from 'adminjs';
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
const uploadDir = path.join(__dirname, '../public/uploads');

if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

// Component Loader for custom image display and upload
export const componentLoader = new ComponentLoader();
const Components = {
  ImageUpload: componentLoader.add('ImageUpload', path.join(__dirname, './components/ImageUpload')),
  ImageDisplay: componentLoader.add('ImageDisplay', path.join(__dirname, './components/ImageDisplay')),
};

// 1. Setup Sequelize instances for each DB
const recyclingDb = new Sequelize({
  dialect: 'sqlite',
  storage: path.join(dbDir, 'recycling.db'),
  logging: false,
});

const displayDb = new Sequelize({
  dialect: 'sqlite',
  storage: path.join(dbDir, 'display.db'),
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
        
        await versionRecord.update({ 
            version_number: newVersion,
            updated_at: new Date()
        });

        return {
          notice: {
            message: `Successfully published ${dbName} database to v${newVersion}. Clients will now be notified to update.`,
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

// Hook to process Base64 string from frontend and save as image file returning full URL
const processBase64Image = (fieldName) => {
  return async (request, context) => {
    if (request.method === 'post' && request.payload && request.payload[fieldName]) {
      const val = request.payload[fieldName];
      if (val.startsWith('data:image/')) {
        const matches = val.match(/^data:([A-Za-z-+\/]+);base64,(.+)$/);
        if (matches && matches.length === 3) {
          let ext = matches[1].split('/')[1] || 'png';
          if (ext === 'jpeg') ext = 'jpg';
          const buffer = Buffer.from(matches[2], 'base64');
          const filename = `${Date.now()}-${Math.round(Math.random()*1E9)}.${ext}`;
          const filepath = path.join(uploadDir, filename);
          fs.writeFileSync(filepath, buffer);
          // Use localhost:3000 for the full domain requirement
          request.payload[fieldName] = `http://localhost:3000/uploads/${filename}`;
        }
      }
    }
    return request;
  };
};

// 4. AdminJS Options
export const adminOptions = {
  resources: [
    { 
      resource: Brand, 
      options: { 
        parent: { name: 'Recycling', icon: 'Settings' }, 
        actions: { 
            publish: publishAction,
            new: { before: [processBase64Image('logo_url')] },
            edit: { before: [processBase64Image('logo_url')] }
        },
        properties: {
          logo_url: {
             components: {
                 edit: Components.ImageUpload,
                 list: Components.ImageDisplay,
                 show: Components.ImageDisplay,
             }
          }
        }
      }
    },
    { 
      resource: PhoneDetail, 
      options: { 
        parent: { name: 'Recycling' },
        actions: {
            new: { before: [processBase64Image('preview_image_url')] },
            edit: { before: [processBase64Image('preview_image_url')] }
        },
        properties: {
          preview_image_url: {
             components: {
                 edit: Components.ImageUpload,
                 list: Components.ImageDisplay,
                 show: Components.ImageDisplay,
             }
          }
        }
      }
    },
    { 
      resource: Banner, 
      options: { 
        parent: { name: 'Content', icon: 'Image' }, 
        actions: { publish: publishAction },
        properties: {
          image_base64: {
            components: {
              edit: Components.ImageUpload,
              list: Components.ImageDisplay,
              show: Components.ImageDisplay,
            }
          }
        }
      } 
    },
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