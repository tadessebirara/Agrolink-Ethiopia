// Agricultural Image Service
// Provides curated free agricultural images from Unsplash, Pexels, and Pixabay
// All images are free for commercial use under their respective licenses

import '../../features/marketplace/models/product_category.dart';
import 'package:mobile_app/features/provider/expert/models/expert_specialization.dart';

class AgriImages {
  AgriImages._();

  // ============================================================
  // IMAGE CATEGORIES
  // ============================================================

  // Farmer - Crops & Fields
  static const List<String> farmerCrops = [
    'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=800&q=80',
    'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=800&q=80',
    'https://images.unsplash.com/photo-1598478305899-5c7b5b0a9c2e?w=800&q=80',
    'https://images.pexels.com/photos/247431/pexels-photo-247431.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.pexels.com/photos/1072824/pexels-photo-1072824.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.unsplash.com/photo-1625244724120-13a6e3c0e7b2?w=800&q=80',
    'https://images.unsplash.com/photo-1593113598332-cd288d649433?w=800&q=80',
  ];

  // Farmer - Vegetables
  static const List<String> farmerVegetables = [
    'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&q=80',
    'https://images.unsplash.com/photo-1566385101042-1a0aa0c1268c?w=800&q=80',
    'https://images.pexels.com/photos/533342/pexels-photo-533342.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.unsplash.com/photo-1567306226416-28f0efdc88ce?w=800&q=80',
    'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?auto=compress&cs=tinysrgb&w=800',
  ];

  // Farmer - Fruits
  static const List<String> farmerFruits = [
    'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=800&q=80',
    'https://images.unsplash.com/photo-1553279768-80d312ae063c?w=800&q=80',
    'https://images.pexels.com/photos/1092730/pexels-photo-1092730.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.unsplash.com/photo-1571771894821-ce9b60d1a054?w=800&q=80',
    'https://images.pexels.com/photos/1132047/pexels-photo-1132047.jpeg?auto=compress&cs=tinysrgb&w=800',
  ];

  // Farmer - Livestock
  static const List<String> farmerLivestock = [
    'https://images.unsplash.com/photo-1516434783472-1728960bc5a2?w=800&q=80',
    'https://images.unsplash.com/photo-1504257432389-52343af38ae3?w=800&q=80',
    'https://images.pexels.com/photos/326055/pexels-photo-326055.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.unsplash.com/photo-1558195522-8f5e4b7e8d0c?w=800&q=80',
    'https://images.pexels.com/photos/1555981/pexels-photo-1555981.jpeg?auto=compress&cs=tinysrgb&w=800',
  ];

  // Farmer - Seeds & Seedlings
  static const List<String> farmerSeeds = [
    'https://images.unsplash.com/photo-1585320806297-9794b3e4ee39?w=800&q=80',
    'https://images.unsplash.com/photo-1625244724120-13a6e3c0e7b2?w=800&q=80',
    'https://images.pexels.com/photos/6188014/pexels-photo-6188014.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.unsplash.com/photo-1593113598332-cd288d649433?w=800&q=80',
  ];

  // Supplier - Fertilizers & Chemicals
  static const List<String> supplierFertilizers = [
    'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80',
    'https://images.unsplash.com/photo-1622456394040-6b8b8e8e8e8e?w=800&q=80',
    'https://images.pexels.com/photos/4404683/pexels-photo-4404683.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800&q=80',
  ];

  // Supplier - Farm Tools & Equipment
  static const List<String> supplierTools = [
    'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80',
    'https://images.unsplash.com/photo-1558618047-3c8c76ca7d13?w=800&q=80',
    'https://images.pexels.com/photos/4491372/pexels-photo-4491372.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.unsplash.com/photo-1504198453319-5ce911bafcde?w=800&q=80',
    'https://images.pexels.com/photos/209235/pexels-photo-209235.jpeg?auto=compress&cs=tinysrgb&w=800',
  ];

  // Supplier - Irrigation Equipment
  static const List<String> supplierIrrigation = [
    'https://images.unsplash.com/photo-1558618047-3c8c76ca7d13?w=800&q=80',
    'https://images.unsplash.com/photo-1504198453319-5ce911bafcde?w=800&q=80',
    'https://images.pexels.com/photos/4491372/pexels-photo-4491372.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800&q=80',
  ];

  // Expert - Agricultural Consultation
  static const List<String> expertConsultation = [
    'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80',
    'https://images.unsplash.com/photo-1504198453319-5ce911bafcde?w=800&q=80',
    'https://images.pexels.com/photos/4491372/pexels-photo-4491372.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800&q=80',
    'https://images.pexels.com/photos/209235/pexels-photo-209235.jpeg?auto=compress&cs=tinysrgb&w=800',
  ];

  // Expert - Crop Protection
  static const List<String> expertCropProtection = [
    'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80',
    'https://images.unsplash.com/photo-1558618047-3c8c76ca7d13?w=800&q=80',
    'https://images.pexels.com/photos/4491372/pexels-photo-4491372.jpeg?auto=compress&cs=tinysrgb&w=800',
  ];

  // Expert - Farming Education
  static const List<String> expertEducation = [
    'https://images.unsplash.com/photo-1504198453319-5ce911bafcde?w=800&q=80',
    'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800&q=80',
    'https://images.pexels.com/photos/209235/pexels-photo-209235.jpeg?auto=compress&cs=tinysrgb&w=800',
  ];

  // Buyer - Fresh Produce Markets
  static const List<String> buyerProduce = [
    'https://images.unsplash.com/photo-1542838132-92c53300491e?w=800&q=80',
    'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=800&q=80',
    'https://images.pexels.com/photos/264622/pexels-photo-264622.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.unsplash.com/photo-1553279768-80d312ae063c?w=800&q=80',
    'https://images.pexels.com/photos/1092730/pexels-photo-1092730.jpeg?auto=compress&cs=tinysrgb&w=800',
  ];

  // Buyer - Product Collections
  static const List<String> buyerCollections = [
    'https://images.unsplash.com/photo-1542838132-92c53300491e?w=800&q=80',
    'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=800&q=80',
    'https://images.pexels.com/photos/264622/pexels-photo-264622.jpeg?auto=compress&cs=tinysrgb&w=800',
  ];

  // Trader - Wholesale Markets
  static const List<String> traderMarkets = [
    'https://images.unsplash.com/photo-1542838132-92c53300491e?w=800&q=80',
    'https://images.unsplash.com/photo-1558618047-3c8c76ca7d13?w=800&q=80',
    'https://images.pexels.com/photos/4491372/pexels-photo-4491372.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.unsplash.com/photo-1504198453319-5ce911bafcde?w=800&q=80',
  ];

  // Trader - Transportation & Storage
  static const List<String> traderLogistics = [
    'https://images.unsplash.com/photo-1558618047-3c8c76ca7d13?w=800&q=80',
    'https://images.unsplash.com/photo-1504198453319-5ce911bafcde?w=800&q=80',
    'https://images.pexels.com/photos/4491372/pexels-photo-4491372.jpeg?auto=compress&cs=tinysrgb&w=800',
  ];

  // Agent - Farmer Assistance
  static const List<String> agentAssistance = [
    'https://images.unsplash.com/photo-1504198453319-5ce911bafcde?w=800&q=80',
    'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800&q=80',
    'https://images.pexels.com/photos/209235/pexels-photo-209235.jpeg?auto=compress&cs=tinysrgb&w=800',
    'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80',
  ];

  // Agent - Field Activities
  static const List<String> agentField = [
    'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80',
    'https://images.unsplash.com/photo-1558618047-3c8c76ca7d13?w=800&q=80',
    'https://images.pexels.com/photos/4491372/pexels-photo-4491372.jpeg?auto=compress&cs=tinysrgb&w=800',
  ];

  // Agent - Community Support
  static const List<String> agentCommunity = [
    'https://images.unsplash.com/photo-1504198453319-5ce911bafcde?w=800&q=80',
    'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800&q=80',
    'https://images.pexels.com/photos/209235/pexels-photo-209235.jpeg?auto=compress&cs=tinysrgb&w=800',
  ];

  // General Agricultural Backgrounds
  static const List<String> generalBackgrounds = [
    'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=1200&q=80',
    'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=1200&q=80',
    'https://images.pexels.com/photos/247431/pexels-photo-247431.jpeg?auto=compress&cs=tinysrgb&w=1200',
    'https://images.unsplash.com/photo-1598478305899-5c7b5b0a9c2e?w=1200&q=80',
  ];

  // Welcome/Hero Images
  static const List<String> welcomeImages = [
    'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=1200&q=80',
    'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=1200&q=80',
    'https://images.pexels.com/photos/247431/pexels-photo-247431.jpeg?auto=compress&cs=tinysrgb&w=1200',
  ];

  // Empty State Images
  static const List<String> emptyStateImages = [
    'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=400&q=80',
    'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=400&q=80',
    'https://images.pexels.com/photos/247431/pexels-photo-247431.jpeg?auto=compress&cs=tinysrgb&w=400',
  ];

  // ============================================================
  // HELPER METHODS
  // ============================================================

  /// Get a random image from a category list
  static String getRandom(List<String> category) {
    if (category.isEmpty) return _placeholder;
    final index = DateTime.now().millisecondsSinceEpoch % category.length;
    return category[index];
  }

  /// Get an image by index (deterministic)
  static String getByIndex(List<String> category, int index) {
    if (category.isEmpty) return _placeholder;
    return category[index % category.length];
  }

  /// Placeholder image (local asset fallback)
  static const String _placeholder = 'assets/images/placeholder.png';

  /// Get image with fallback
  static String getWithFallback(List<String> category, int index) {
    try {
      return getByIndex(category, index);
    } catch (_) {
      return _placeholder;
    }
  }

  // ============================================================
  // CATEGORY-SPECIFIC GETTERS
  // ============================================================

  // Farmer images
  static String getFarmerCrop(int index) => getByIndex(farmerCrops, index);
  static String getFarmerVegetable(int index) =>
      getByIndex(farmerVegetables, index);
  static String getFarmerFruit(int index) => getByIndex(farmerFruits, index);
  static String getFarmerLivestock(int index) =>
      getByIndex(farmerLivestock, index);
  static String getFarmerSeed(int index) => getByIndex(farmerSeeds, index);

  // Supplier images
  static String getSupplierFertilizer(int index) =>
      getByIndex(supplierFertilizers, index);
  static String getSupplierTool(int index) => getByIndex(supplierTools, index);
  static String getSupplierIrrigation(int index) =>
      getByIndex(supplierIrrigation, index);

  // Expert images
  static String getExpertConsultation(int index) =>
      getByIndex(expertConsultation, index);
  static String getExpertCropProtection(int index) =>
      getByIndex(expertCropProtection, index);
  static String getExpertEducation(int index) =>
      getByIndex(expertEducation, index);

  // Buyer images
  static String getBuyerProduce(int index) => getByIndex(buyerProduce, index);
  static String getBuyerCollection(int index) =>
      getByIndex(buyerCollections, index);

  // Trader images
  static String getTraderMarket(int index) => getByIndex(traderMarkets, index);
  static String getTraderLogistics(int index) =>
      getByIndex(traderLogistics, index);

  // Agent images
  static String getAgentAssistance(int index) =>
      getByIndex(agentAssistance, index);
  static String getAgentField(int index) => getByIndex(agentField, index);
  static String getAgentCommunity(int index) =>
      getByIndex(agentCommunity, index);

  // General
  static String getBackground(int index) =>
      getByIndex(generalBackgrounds, index);
  static String getWelcome(int index) => getByIndex(welcomeImages, index);
  static String getEmptyState(int index) => getByIndex(emptyStateImages, index);

  // ============================================================
  // PRODUCT CATEGORY IMAGE MAPPING
  // ============================================================

  static String getProductCategoryImage(ProductCategory category, int index) {
    switch (category) {
      case ProductCategory.cereals:
        return getFarmerCrop(index);
      case ProductCategory.pulses:
        return getFarmerSeed(index);
      case ProductCategory.vegetables:
        return getFarmerVegetable(index);
      case ProductCategory.fruits:
        return getFarmerFruit(index);
      case ProductCategory.coffee:
        return getFarmerCrop(index);
      case ProductCategory.livestock:
        return getFarmerLivestock(index);
      case ProductCategory.dairy:
        return getFarmerLivestock(index);
      case ProductCategory.poultry:
        return getFarmerLivestock(index);
      case ProductCategory.honey:
        return getFarmerSeed(index);
      case ProductCategory.spices:
        return getFarmerSeed(index);
      case ProductCategory.oilseeds:
        return getFarmerCrop(index);
      default:
        return getFarmerCrop(index);
    }
  }

  // ============================================================
  // EXPERT SPECIALIZATION IMAGE MAPPING
  // ============================================================

  static String getExpertSpecializationImage(
    ExpertSpecialization spec,
    int index,
  ) {
    switch (spec) {
      case ExpertSpecialization.cropProduction:
      case ExpertSpecialization.soilScience:
        return getExpertConsultation(index);
      case ExpertSpecialization.plantPathology:
        return getExpertCropProtection(index);
      case ExpertSpecialization.animalHealth:
      case ExpertSpecialization.animalProduction:
        return getExpertConsultation(index);
      case ExpertSpecialization.horticulture:
      case ExpertSpecialization.fruitProduction:
        return getExpertEducation(index);
      case ExpertSpecialization.irrigation:
      case ExpertSpecialization.agriculturalEngineering:
        return getExpertCropProtection(index);
      case ExpertSpecialization.poultryProduction:
      case ExpertSpecialization.beekeeping:
        return getExpertConsultation(index);
      default:
        return getExpertConsultation(index);
    }
  }
}
