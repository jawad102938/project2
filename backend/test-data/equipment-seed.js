/**
 * Test Equipment Data for Phase 7
 * Run this script to populate MongoDB with sample equipment
 * 
 * Usage: node backend/test-data/equipment-seed.js
 */

const mongoose = require('mongoose');
require('dotenv').config();

// Equipment Model Schema (matches backend/models/Equipment.js)
const equipmentSchema = new mongoose.Schema({
  name: String,
  category: String,
  subcategory: String,
  description: String,
  specifications: mongoose.Schema.Types.Mixed,
  images: [{ url: String, caption: String }],
  rentalTerms: {
    dailyRate: Number,
    weeklyRate: Number,
    monthlyRate: Number,
    securityDeposit: Number,
    minRentalDays: Number,
    maxRentalDays: Number,
  },
  inventory: {
    totalUnits: Number,
    availableUnits: Number,
    inUseUnits: Number,
    maintenanceUnits: Number,
  },
  condition: String,
  requiresDoctorRecommendation: Boolean,
  deliveryInformation: {
    requiresSetup: Boolean,
    setupTime: Number,
    requiresTraining: Boolean,
    weight: Number,
    dimensions: {
      length: Number,
      width: Number,
      height: Number,
    },
  },
  isActive: Boolean,
  lowStockAlert: Number,
  totalRentals: Number,
  rating: {
    average: Number,
    count: Number,
  },
}, { timestamps: true });

const Equipment = mongoose.model('Equipment', equipmentSchema);

// Test Equipment Data
const testEquipment = [
  // 1. Mobility - Wheelchair
  {
    name: "Standard Manual Wheelchair",
    category: "Mobility",
    subcategory: "Manual Wheelchair",
    description: "Lightweight aluminum wheelchair with adjustable armrests and footrests. Suitable for indoor and outdoor use. Foldable for easy storage and transport.",
    specifications: {
      weight: "15 kg",
      maxCapacity: "120 kg",
      seatWidth: "18 inches",
      material: "Aluminum frame",
      foldable: true,
      brakeType: "Hand brakes",
    },
    images: [
      {
        url: "https://images.unsplash.com/photo-1633613286991-611fe299c4be?w=400&h=400&fit=crop",
        caption: "Standard Manual Wheelchair",
      },
    ],
    rentalTerms: {
      dailyRate: 10,
      weeklyRate: 60,
      monthlyRate: 200,
      securityDeposit: 50,
      minRentalDays: 1,
      maxRentalDays: 90,
    },
    inventory: {
      totalUnits: 10,
      availableUnits: 8,
      inUseUnits: 2,
      maintenanceUnits: 0,
    },
    condition: "Good",
    requiresDoctorRecommendation: false,
    deliveryInformation: {
      requiresSetup: false,
      setupTime: 0,
      requiresTraining: false,
      weight: 15,
      dimensions: {
        length: 100,
        width: 60,
        height: 90,
      },
    },
    isActive: true,
    lowStockAlert: 2,
    totalRentals: 15,
    rating: {
      average: 4.5,
      count: 12,
    },
  },

  // 2. Respiratory - Oxygen Concentrator
  {
    name: "Portable Oxygen Concentrator",
    category: "Respiratory",
    subcategory: "Oxygen Therapy",
    description: "Medical-grade portable oxygen concentrator for respiratory therapy. Provides continuous oxygen flow with adjustable settings. Quiet operation and energy efficient.",
    specifications: {
      oxygenFlow: "1-5 L/min",
      oxygenPurity: "90-96%",
      batteryLife: "4 hours",
      weight: "5 kg",
      noiseLevel: "45 dB",
      powerConsumption: "350W",
    },
    images: [
      {
        url: "https://images.unsplash.com/photo-1584515933487-779824d29309?w=400&h=400&fit=crop",
        caption: "Portable Oxygen Concentrator",
      },
    ],
    rentalTerms: {
      dailyRate: 25,
      weeklyRate: 150,
      monthlyRate: 500,
      securityDeposit: 200,
      minRentalDays: 3,
      maxRentalDays: 180,
    },
    inventory: {
      totalUnits: 5,
      availableUnits: 3,
      inUseUnits: 2,
      maintenanceUnits: 0,
    },
    condition: "Excellent",
    requiresDoctorRecommendation: true,
    deliveryInformation: {
      requiresSetup: true,
      setupTime: 30,
      requiresTraining: true,
      weight: 5,
      dimensions: {
        length: 40,
        width: 30,
        height: 50,
      },
    },
    isActive: true,
    lowStockAlert: 1,
    totalRentals: 8,
    rating: {
      average: 4.8,
      count: 7,
    },
  },

  // 3. Monitoring - Blood Pressure Monitor
  {
    name: "Digital Blood Pressure Monitor",
    category: "Monitoring",
    subcategory: "Vital Signs",
    description: "Automatic digital blood pressure monitor with large LCD display. Measures systolic and diastolic pressure, pulse rate, and irregular heartbeat detection.",
    specifications: {
      measurementRange: "0-299 mmHg",
      accuracy: "±3 mmHg",
      displayType: "LCD",
      memory: "90 readings",
      cuffSize: "22-42 cm",
      batteryType: "4 AA batteries",
    },
    images: [
      {
        url: "https://images.unsplash.com/photo-1615486511262-2f5bbb770c8e?w=400&h=400&fit=crop",
        caption: "Digital Blood Pressure Monitor",
      },
    ],
    rentalTerms: {
      dailyRate: 5,
      weeklyRate: 30,
      monthlyRate: 100,
      securityDeposit: 30,
      minRentalDays: 1,
      maxRentalDays: 60,
    },
    inventory: {
      totalUnits: 15,
      availableUnits: 12,
      inUseUnits: 3,
      maintenanceUnits: 0,
    },
    condition: "Good",
    requiresDoctorRecommendation: false,
    deliveryInformation: {
      requiresSetup: false,
      setupTime: 0,
      requiresTraining: false,
      weight: 0.5,
      dimensions: {
        length: 15,
        width: 12,
        height: 8,
      },
    },
    isActive: true,
    lowStockAlert: 3,
    totalRentals: 25,
    rating: {
      average: 4.3,
      count: 18,
    },
  },

  // 4. Daily Living - Hospital Bed
  {
    name: "Adjustable Hospital Bed",
    category: "Daily_Living",
    subcategory: "Patient Care",
    description: "Electrically adjustable hospital bed with side rails and mattress. Multiple position settings for head and foot elevation. Suitable for home care and recovery.",
    specifications: {
      adjustability: "Electric",
      positions: "Head, Foot, Height",
      mattressIncluded: true,
      sideRails: "Full length",
      weightCapacity: "200 kg",
      bedSize: "Single (190 x 90 cm)",
    },
    images: [
      {
        url: "https://images.unsplash.com/photo-1631248051174-0234a48bc433?w=400&h=400&fit=crop",
        caption: "Adjustable Hospital Bed",
      },
    ],
    rentalTerms: {
      dailyRate: 30,
      weeklyRate: 180,
      monthlyRate: 600,
      securityDeposit: 300,
      minRentalDays: 7,
      maxRentalDays: 365,
    },
    inventory: {
      totalUnits: 8,
      availableUnits: 5,
      inUseUnits: 3,
      maintenanceUnits: 0,
    },
    condition: "Good",
    requiresDoctorRecommendation: false,
    deliveryInformation: {
      requiresSetup: true,
      setupTime: 60,
      requiresTraining: true,
      weight: 80,
      dimensions: {
        length: 210,
        width: 100,
        height: 120,
      },
    },
    isActive: true,
    lowStockAlert: 2,
    totalRentals: 20,
    rating: {
      average: 4.6,
      count: 15,
    },
  },

  // 5. Mobility - Walking Crutches
  {
    name: "Adjustable Aluminum Crutches (Pair)",
    category: "Mobility",
    subcategory: "Walking Aids",
    description: "Lightweight aluminum crutches with comfortable padded grips and underarm pads. Height adjustable to fit users from 4'6\" to 6'6\". Non-slip rubber tips.",
    specifications: {
      material: "Aluminum",
      adjustableHeight: "4'6\" to 6'6\"",
      weightCapacity: "100 kg per crutch",
      gripType: "Ergonomic padded",
      tipType: "Non-slip rubber",
      weight: "1.5 kg per crutch",
    },
    images: [
      {
        url: "https://images.unsplash.com/photo-1603398938378-e54eab446dde?w=400&h=400&fit=crop",
        caption: "Adjustable Aluminum Crutches",
      },
    ],
    rentalTerms: {
      dailyRate: 3,
      weeklyRate: 18,
      monthlyRate: 60,
      securityDeposit: 20,
      minRentalDays: 1,
      maxRentalDays: 90,
    },
    inventory: {
      totalUnits: 20,
      availableUnits: 16,
      inUseUnits: 4,
      maintenanceUnits: 0,
    },
    condition: "Good",
    requiresDoctorRecommendation: false,
    deliveryInformation: {
      requiresSetup: false,
      setupTime: 0,
      requiresTraining: false,
      weight: 3,
      dimensions: {
        length: 140,
        width: 10,
        height: 10,
      },
    },
    isActive: true,
    lowStockAlert: 4,
    totalRentals: 35,
    rating: {
      average: 4.2,
      count: 22,
    },
  },

  // 6. Respiratory - Nebulizer
  {
    name: "Compressor Nebulizer Machine",
    category: "Respiratory",
    subcategory: "Respiratory Therapy",
    description: "Compact nebulizer for efficient medication delivery for asthma, COPD, and other respiratory conditions. Quiet operation with complete accessory kit included.",
    specifications: {
      type: "Compressor",
      particleSize: "0.5-10 microns",
      medicationCapacity: "10 ml",
      noiseLevel: "50 dB",
      nebulizerRate: "0.25 ml/min",
      accessories: "Mask, mouthpiece, tubing",
    },
    images: [
      {
        url: "https://images.unsplash.com/photo-1603398938378-e54eab446dde?w=400&h=400&fit=crop",
        caption: "Compressor Nebulizer",
      },
    ],
    rentalTerms: {
      dailyRate: 8,
      weeklyRate: 45,
      monthlyRate: 150,
      securityDeposit: 50,
      minRentalDays: 1,
      maxRentalDays: 120,
    },
    inventory: {
      totalUnits: 12,
      availableUnits: 9,
      inUseUnits: 3,
      maintenanceUnits: 0,
    },
    condition: "Excellent",
    requiresDoctorRecommendation: true,
    deliveryInformation: {
      requiresSetup: false,
      setupTime: 15,
      requiresTraining: true,
      weight: 2,
      dimensions: {
        length: 25,
        width: 20,
        height: 15,
      },
    },
    isActive: true,
    lowStockAlert: 2,
    totalRentals: 18,
    rating: {
      average: 4.7,
      count: 14,
    },
  },
];

// Seed Function
async function seedEquipment() {
  try {
    console.log('🔌 Connecting to MongoDB...');
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('✅ MongoDB Connected!');

    console.log('🗑️  Clearing existing equipment...');
    await Equipment.deleteMany({});

    console.log('📦 Inserting test equipment...');
    const inserted = await Equipment.insertMany(testEquipment);
    
    console.log(`✅ Successfully inserted ${inserted.length} equipment items!`);
    console.log('\n📋 Equipment Summary:');
    inserted.forEach((eq, index) => {
      console.log(`  ${index + 1}. ${eq.name} (${eq.category}) - $${eq.rentalTerms.dailyRate}/day`);
    });

    console.log('\n🎉 Test data seeded successfully!');
    console.log('\n📝 You can now test the equipment rental system.');
    
  } catch (error) {
    console.error('❌ Error seeding equipment:', error);
  } finally {
    await mongoose.connection.close();
    console.log('\n🔌 MongoDB connection closed.');
  }
}

// Run if executed directly
if (require.main === module) {
  seedEquipment();
}

module.exports = { testEquipment };

