// =============================================================================
// MongoDB Schema Template (Mongoose)
// Copyright (c) 2025 James J Ter Beest III. All Rights Reserved.
// =============================================================================
// Usage: Adapt schema patterns for your domain entities
// Docs: https://mongoosejs.com/docs/guide.html
// =============================================================================

const mongoose = require('mongoose');
const { Schema } = mongoose;

// =============================================================================
// Base Schema Options (reuse across schemas)
// =============================================================================
const baseOptions = {
  timestamps: true, // Adds createdAt, updatedAt
  toJSON: {
    virtuals: true,
    transform: (doc, ret) => {
      ret.id = ret._id;
      delete ret._id;
      delete ret.__v;
      return ret;
    }
  }
};

// =============================================================================
// Example: User Schema (Embedding Pattern)
// =============================================================================
const addressSchema = new Schema({
  street: { type: String, required: true },
  city: { type: String, required: true },
  state: { type: String, required: true },
  zipCode: { type: String, required: true },
  country: { type: String, default: 'USA' }
}, { _id: false }); // No _id for embedded docs

const userSchema = new Schema({
  // Identity
  email: {
    type: String,
    required: [true, 'Email is required'],
    unique: true,
    lowercase: true,
    trim: true,
    match: [/^\S+@\S+\.\S+$/, 'Invalid email format']
  },

  // Profile (embedded - accessed together)
  profile: {
    firstName: { type: String, required: true, trim: true },
    lastName: { type: String, required: true, trim: true },
    avatar: String,
    bio: { type: String, maxlength: 500 }
  },

  // Address (embedded subdocument)
  address: addressSchema,

  // Settings (embedded - user-specific)
  settings: {
    notifications: { type: Boolean, default: true },
    theme: { type: String, enum: ['light', 'dark', 'system'], default: 'system' },
    language: { type: String, default: 'en' }
  },

  // Status
  status: {
    type: String,
    enum: ['active', 'inactive', 'suspended'],
    default: 'active',
    index: true
  },

  // References (for data accessed separately)
  organizationId: {
    type: Schema.Types.ObjectId,
    ref: 'Organization',
    index: true
  },

  // Bounded array (limit growth)
  roles: {
    type: [{ type: String, enum: ['user', 'admin', 'moderator'] }],
    default: ['user'],
    validate: [arr => arr.length <= 5, 'Maximum 5 roles allowed']
  },

  // Soft delete
  deletedAt: Date

}, baseOptions);

// Indexes for query patterns
userSchema.index({ email: 1 }); // Unique already creates index
userSchema.index({ 'profile.lastName': 1, 'profile.firstName': 1 });
userSchema.index({ organizationId: 1, status: 1 });
userSchema.index({ deletedAt: 1 }, { sparse: true });

// Virtual for full name
userSchema.virtual('profile.fullName').get(function() {
  return `${this.profile.firstName} ${this.profile.lastName}`;
});

// Pre-save hook
userSchema.pre('save', function(next) {
  // Add any pre-save logic here
  next();
});

// Static methods
userSchema.statics.findByEmail = function(email) {
  return this.findOne({ email: email.toLowerCase(), deletedAt: null });
};

userSchema.statics.findActiveByOrg = function(orgId) {
  return this.find({ organizationId: orgId, status: 'active', deletedAt: null });
};

// Instance methods
userSchema.methods.softDelete = function() {
  this.deletedAt = new Date();
  this.status = 'inactive';
  return this.save();
};

const User = mongoose.model('User', userSchema);

// =============================================================================
// Example: Order Schema (Reference Pattern)
// =============================================================================
const orderItemSchema = new Schema({
  productId: { type: Schema.Types.ObjectId, ref: 'Product', required: true },
  name: { type: String, required: true }, // Denormalized for display
  quantity: { type: Number, required: true, min: 1 },
  unitPrice: { type: Number, required: true, min: 0 },
  totalPrice: { type: Number, required: true, min: 0 }
}, { _id: false });

const orderSchema = new Schema({
  // Reference to user (separate entity)
  userId: {
    type: Schema.Types.ObjectId,
    ref: 'User',
    required: true,
    index: true
  },

  // Order number (application-generated)
  orderNumber: {
    type: String,
    required: true,
    unique: true
  },

  // Bounded array of items (typically < 100)
  items: {
    type: [orderItemSchema],
    validate: [arr => arr.length > 0 && arr.length <= 100, 'Order must have 1-100 items']
  },

  // Computed totals
  subtotal: { type: Number, required: true, min: 0 },
  tax: { type: Number, required: true, min: 0 },
  total: { type: Number, required: true, min: 0 },

  // Status workflow
  status: {
    type: String,
    enum: ['pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled'],
    default: 'pending',
    index: true
  },

  // Shipping address (snapshot at order time)
  shippingAddress: addressSchema,

  // Timestamps for status changes
  confirmedAt: Date,
  shippedAt: Date,
  deliveredAt: Date,
  cancelledAt: Date

}, baseOptions);

// Compound indexes for query patterns
orderSchema.index({ userId: 1, createdAt: -1 }); // User's orders by date
orderSchema.index({ status: 1, createdAt: -1 }); // Orders by status
orderSchema.index({ orderNumber: 1 }); // Lookup by order number

// Pre-save: calculate totals
orderSchema.pre('save', function(next) {
  if (this.isModified('items')) {
    this.subtotal = this.items.reduce((sum, item) => sum + item.totalPrice, 0);
    this.total = this.subtotal + this.tax;
  }
  next();
});

const Order = mongoose.model('Order', orderSchema);

// =============================================================================
// Example: Aggregation Pipelines
// =============================================================================

// Get user's order summary
const getUserOrderSummary = async (userId) => {
  return Order.aggregate([
    { $match: { userId: new mongoose.Types.ObjectId(userId) } },
    {
      $group: {
        _id: '$userId',
        totalOrders: { $sum: 1 },
        totalSpent: { $sum: '$total' },
        avgOrderValue: { $avg: '$total' },
        lastOrderDate: { $max: '$createdAt' }
      }
    }
  ]);
};

// Get orders by status with pagination
const getOrdersByStatus = async (status, page = 1, limit = 20) => {
  const skip = (page - 1) * limit;

  return Order.aggregate([
    { $match: { status } },
    { $sort: { createdAt: -1 } },
    {
      $facet: {
        data: [{ $skip: skip }, { $limit: limit }],
        total: [{ $count: 'count' }]
      }
    }
  ]);
};

// =============================================================================
// Connection and Export
// =============================================================================
const connectDB = async (uri) => {
  try {
    await mongoose.connect(uri, {
      // Connection options
    });
    console.log('MongoDB connected');
  } catch (error) {
    console.error('MongoDB connection error:', error);
    process.exit(1);
  }
};

module.exports = {
  User,
  Order,
  connectDB,
  getUserOrderSummary,
  getOrdersByStatus
};
