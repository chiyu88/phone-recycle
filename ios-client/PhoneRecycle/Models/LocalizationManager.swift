import SwiftUI
import Combine

@MainActor
class LocalizationManager: ObservableObject {
    static let shared = LocalizationManager()
    
    @Published var selectedLanguage: String = UserDefaults.standard.string(forKey: "selectedLanguage") ?? "en"
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        // Observe UserDefaults changes to stay in sync with @AppStorage used in Views
        NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)
            .sink { [weak self] _ in
                guard let self = self else { return }
                let newLang = UserDefaults.standard.string(forKey: "selectedLanguage") ?? "en"
                if self.selectedLanguage != newLang {
                    self.selectedLanguage = newLang
                }
            }
            .store(in: &cancellables)
    }
    
    private let translations: [String: [String: String]] = [
        "en": [
            "home": "Recycling",
            "orders": "Shipments",
            "settings": "Settings",
            "search_placeholder": "Search mobile products...",
            "certified_channels": "Certified Channels",
            "view_all": "VIEW ALL",
            "verified": "VERIFIED",
            "profile": "PROFILE",
            "company": "COMPANY",
            "app_preferences": "APP PREFERENCES",
            "language": "Language",
            "notifications": "Notifications",
            "privacy_security": "Privacy & Security",
            "enabled": "Enabled",
            "about_recyclehub": "About RecycleHub",
            "mission_statement": "Read Mission Statement",
            "submit_shipment": "Submit Shipment",
            "shipment_subtitle": "Log your outbound B2B recycling orders",
            "sender_name": "SENDER NAME",
            "phone_number": "PHONE NUMBER",
            "courier_company": "COURIER COMPANY",
            "tracking_number": "TRACKING NUMBER",
            "device_details": "DEVICE DETAILS & MANIFEST",
            "visual_documentation": "VISUAL DOCUMENTATION",
            "recycling_protocol": "Recycling Protocol",
            "select_courier": "Select Courier",
            "pallet": "Pallet",
            "label": "Label",
            "loading_db": "Loading Database...",
            "cancel": "Cancel",
            "select_language": "Select Language",
            "market_alert": "MARKET ALERT",
            "company_name": "Global Resource Solutions Ltd.",
            "partner_info": "B2B Industrial Tier 1 Partner",
            "mission_statement_desc": "Leading the global transition to a circular economy through data-driven logistics and industrial-grade processing."
        ],
        "fr": [
            "home": "Recyclage",
            "orders": "Expéditions",
            "settings": "Paramètres",
            "search_placeholder": "Rechercher des produits mobiles...",
            "certified_channels": "Canaux Certifiés",
            "view_all": "VOIR TOUT",
            "verified": "VÉRIFIÉ",
            "profile": "PROFIL",
            "company": "ENTREPRISE",
            "app_preferences": "PRÉFÉRENCES DE L'APP",
            "language": "Langue",
            "notifications": "Notifications",
            "privacy_security": "Confidentialité et Sécurité",
            "enabled": "Activé",
            "about_recyclehub": "À propos de RecycleHub",
            "mission_statement": "Lire l'énoncé de mission",
            "submit_shipment": "Soumettre l'expédition",
            "shipment_subtitle": "Enregistrez vos commandes de recyclage B2B",
            "sender_name": "NOM DE L'EXPÉDITEUR",
            "phone_number": "NUMÉRO DE TÉLÉPHONE",
            "courier_company": "ENTREPRISE DE COURRIER",
            "tracking_number": "NUMÉRO DE SUIVI",
            "device_details": "DÉTAILS DE L'APPAREIL ET MANIFESTE",
            "visual_documentation": "DOCUMENTATION VISUELLE",
            "recycling_protocol": "Protocole de recyclage",
            "select_courier": "Sélectionner le coursier",
            "pallet": "Palette",
            "label": "Étiquette",
            "loading_db": "Chargement de la base de données...",
            "cancel": "Annuler",
            "select_language": "Choisir la langue",
            "market_alert": "ALERTE MARCHÉ",
            "company_name": "Global Resource Solutions Ltd.",
            "partner_info": "Partenaire industriel B2B de niveau 1",
            "mission_statement_desc": "Mener la transition mondiale vers une économie circulaire grâce à une logistique axée sur les données et un traitement de qualité industrielle."
        ],
        "zh": [
            "home": "回收",
            "orders": "物流",
            "settings": "设置",
            "search_placeholder": "搜索移动产品...",
            "certified_channels": "认证渠道",
            "view_all": "查看全部",
            "verified": "已认证",
            "profile": "个人资料",
            "company": "公司",
            "app_preferences": "应用偏好",
            "language": "语言",
            "notifications": "通知",
            "privacy_security": "隐私与安全",
            "enabled": "已启用",
            "about_recyclehub": "关于 RecycleHub",
            "mission_statement": "阅读使命宣言",
            "submit_shipment": "提交货运",
            "shipment_subtitle": "记录您的 B2B 回收订单",
            "sender_name": "发件人姓名",
            "phone_number": "电话号码",
            "courier_company": "快递公司",
            "tracking_number": "物流单号",
            "device_details": "设备详情与清单",
            "visual_documentation": "视觉文档",
            "recycling_protocol": "回收协议",
            "select_courier": "选择快递",
            "pallet": "托盘",
            "label": "标签",
            "loading_db": "加载数据库...",
            "cancel": "取消",
            "select_language": "选择语言",
            "market_alert": "市场警报",
            "company_name": "全球资源解决方案有限公司",
            "partner_info": "B2B 工业一级合作伙伴",
            "mission_statement_desc": "通过数据驱动的物流和工业级处理，引领全球向循环经济转型。"
        ]
    ]
    
    func t(_ key: String) -> String {
        return translations[selectedLanguage]?[key] ?? key
    }
}
