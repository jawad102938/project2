const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
require('dotenv').config();

async function recreateAlamgirUser() {
  try {
    // Connect to MongoDB
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('🔌 Connected to MongoDB');

    // Delete existing Alamgir user if exists
    await mongoose.connection.db.collection('users').deleteOne({ email: 'alamgir@welfare.com' });
    console.log('🗑️  Deleted existing Alamgir user');

    // Delete existing Alamgir profile if exists
    const existingAlamgir = await mongoose.connection.db.collection('alamgirs').findOne({ /* query */ });
    if (existingAlamgir) {
      await mongoose.connection.db.collection('alamgirs').deleteOne({ _id: existingAlamgir._id });
      console.log('🗑️  Deleted existing Alamgir profile');
    }

    // Create Alamgir user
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

    // Create minimal Alamgir profile (all fields now optional with defaults)
    const alamgirResult = await mongoose.connection.db.collection('alamgirs').insertOne({
      user: userResult.insertedId,
      servicesOffered: ['medical_equipment_rental'],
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

recreateAlamgirUser();
