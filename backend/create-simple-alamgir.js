const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
require('dotenv').config();

async function createSimpleAlamgirUser() {
  try {
    // Connect to MongoDB
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('🔌 Connected to MongoDB');

    // Check if Alamgir user already exists
    const existingUser = await mongoose.connection.db.collection('users').findOne({ email: 'alamgir@welfare.com' });
    if (existingUser) {
      console.log('✅ Alamgir user already exists');
      return;
    }

    // Create Alamgir user directly in MongoDB
    const hashedPassword = await bcrypt.hash('alamgir123', 12);
    
    const userResult = await mongoose.connection.db.collection('users').insertOne({
      email: 'alamgir@welfare.com',
      password: hashedPassword,
      role: 'alamgir',
      status: 'active',
      createdAt: new Date(),
      updatedAt: new Date()
    });

    console.log('✅ User created with ID:', userResult.insertedId);

    // Create minimal Alamgir profile
    const alamgirResult = await mongoose.connection.db.collection('alamgirs').insertOne({
      user: userResult.insertedId,
      firstName: 'Alamgir',
      lastName: 'Welfare',
      phone: '+8801234567890',
      companyName: 'Alamgir Welfare Foundation',
      businessLicense: 'ALM-WF-2024-001',
      servicesOffered: ['medical_equipment_rental'],
      address: {
        street: '123 Welfare Street',
        city: 'Dhaka',
        state: 'Dhaka',
        zipCode: '1000',
        country: 'Bangladesh'
      },
      isActive: true,
      createdAt: new Date(),
      updatedAt: new Date()
    });

    console.log('✅ Alamgir profile created with ID:', alamgirResult.insertedId);
    console.log('✅ Alamgir user created successfully!');
    console.log('📧 Email: alamgir@welfare.com');
    console.log('🔑 Password: alamgir123');
    console.log('👤 Name: Alamgir Welfare');

  } catch (error) {
    console.error('❌ Error creating Alamgir user:', error);
  } finally {
    await mongoose.disconnect();
    console.log('🔌 MongoDB connection closed');
  }
}

createSimpleAlamgirUser();
