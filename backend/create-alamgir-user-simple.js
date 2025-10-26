const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
require('dotenv').config();

async function createAlamgirUser() {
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

    // Create Alamgir profile directly in MongoDB
    const alamgirResult = await mongoose.connection.db.collection('alamgirs').insertOne({
      user: userResult.insertedId,
      firstName: 'Alamgir',
      lastName: 'Welfare',
      phone: '+8801234567890',
      companyName: 'Alamgir Welfare Foundation',
      businessLicense: 'ALM-WF-2024-001',
      servicesOffered: ['medical_equipment_rental', 'home_healthcare'],
      address: {
        street: '123 Welfare Street',
        city: 'Dhaka',
        state: 'Dhaka',
        zipCode: '1000',
        country: 'Bangladesh'
      },
      operatingHours: {
        monday: { open: '09:00', close: '17:00', isOpen: true },
        tuesday: { open: '09:00', close: '17:00', isOpen: true },
        wednesday: { open: '09:00', close: '17:00', isOpen: true },
        thursday: { open: '09:00', close: '17:00', isOpen: true },
        friday: { open: '09:00', close: '17:00', isOpen: true },
        saturday: { open: '09:00', close: '13:00', isOpen: true },
        sunday: { open: '09:00', close: '13:00', isOpen: false }
      },
      emergencyContact: {
        name: 'Emergency Contact',
        phone: '+8801234567891',
        relationship: 'Colleague'
      },
      isActive: true,
      department: 'Equipment Management',
      position: 'Equipment Coordinator',
      employeeId: 'ALM001',
      createdAt: new Date(),
      updatedAt: new Date()
    });

    console.log('✅ Alamgir profile created with ID:', alamgirResult.insertedId);
    console.log('✅ Alamgir user created successfully!');
    console.log('📧 Email: alamgir@welfare.com');
    console.log('🔑 Password: alamgir123');
    console.log('👤 Name: Alamgir Welfare');
    console.log('🏢 Department: Equipment Management');

  } catch (error) {
    console.error('❌ Error creating Alamgir user:', error);
  } finally {
    await mongoose.disconnect();
    console.log('🔌 MongoDB connection closed');
  }
}

createAlamgirUser();
