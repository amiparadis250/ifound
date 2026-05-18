import swaggerJsdoc from 'swagger-jsdoc';

const options: swaggerJsdoc.Options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'iFound API',
      version: '1.0.0',
      description: 'Lost & Found platform API for Kigali, Rwanda. Uses JSend response format.',
    },
    servers: [
      { url: 'http://localhost:3000', description: 'Development' },
    ],
    components: {
      securitySchemes: {
        bearerAuth: { type: 'http', scheme: 'bearer', bearerFormat: 'JWT' },
      },
      schemas: {
        JSendSuccess: {
          type: 'object',
          properties: {
            status: { type: 'string', example: 'success' },
            data: { type: 'object' },
          },
        },
        JSendFail: {
          type: 'object',
          properties: {
            status: { type: 'string', example: 'fail' },
            data: { type: 'object' },
          },
        },
        JSendError: {
          type: 'object',
          properties: {
            status: { type: 'string', example: 'error' },
            message: { type: 'string' },
          },
        },
        User: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            email: { type: 'string' },
            name: { type: 'string' },
            avatar: { type: 'string', nullable: true },
            bio: { type: 'string', nullable: true },
            location: { type: 'string', nullable: true },
            verified: { type: 'boolean' },
            createdAt: { type: 'string', format: 'date-time' },
          },
        },
        Item: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            type: { type: 'string', enum: ['LOST', 'FOUND'] },
            status: { type: 'string', enum: ['ACTIVE', 'RESOLVED', 'EXPIRED'] },
            name: { type: 'string' },
            description: { type: 'string' },
            category: { type: 'string', enum: ['ELECTRONICS', 'PERSONAL_ITEMS', 'DOCUMENTS', 'KEYS', 'OTHERS'] },
            photos: { type: 'array', items: { type: 'string' } },
            latitude: { type: 'number' },
            longitude: { type: 'number' },
            locationName: { type: 'string' },
            reward: { type: 'number', nullable: true },
            contactPref: { type: 'string', enum: ['IN_APP', 'PHONE'] },
            lostDate: { type: 'string', format: 'date-time', nullable: true },
            lostTime: { type: 'string', nullable: true },
            userId: { type: 'string' },
            createdAt: { type: 'string', format: 'date-time' },
            user: { type: 'object', properties: { id: { type: 'string' }, name: { type: 'string' }, avatar: { type: 'string', nullable: true } } },
          },
        },
        Claim: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            itemId: { type: 'string', format: 'uuid' },
            claimantId: { type: 'string', format: 'uuid' },
            hiddenDetail: { type: 'string' },
            lastLocation: { type: 'string', nullable: true },
            rewardConfirmed: { type: 'boolean' },
            status: { type: 'string', enum: ['PENDING', 'APPROVED', 'REJECTED'] },
            createdAt: { type: 'string', format: 'date-time' },
          },
        },
        Message: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            content: { type: 'string' },
            senderId: { type: 'string' },
            receiverId: { type: 'string' },
            read: { type: 'boolean' },
            createdAt: { type: 'string', format: 'date-time' },
          },
        },
        Conversation: {
          type: 'object',
          properties: {
            partnerId: { type: 'string' },
            partner: { type: 'object', properties: { id: { type: 'string' }, name: { type: 'string' }, avatar: { type: 'string', nullable: true } } },
            lastMessage: { type: 'string' },
            lastMessageAt: { type: 'string', format: 'date-time' },
            unread: { type: 'boolean' },
          },
        },
        Notification: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            type: { type: 'string', enum: ['MATCH_FOUND', 'CLAIM_RECEIVED', 'CLAIM_APPROVED', 'CLAIM_REJECTED', 'MESSAGE'] },
            title: { type: 'string' },
            body: { type: 'string' },
            data: { type: 'object', nullable: true },
            read: { type: 'boolean' },
            createdAt: { type: 'string', format: 'date-time' },
          },
        },
      },
    },
    paths: {
      // ==================== AUTH ====================
      '/api/auth/send-code': {
        post: {
          tags: ['Auth'],
          summary: 'Send OTP verification code to email',
          description: 'Creates user if not exists, generates 6-digit OTP, sends via Resend email',
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['email'],
                  properties: { email: { type: 'string', format: 'email', example: 'user@example.com' } },
                },
              },
            },
          },
          responses: {
            '200': { description: 'Code sent successfully', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { type: 'object', properties: { message: { type: 'string', example: 'Verification code sent to your email' } } } } } } } },
            '400': { description: 'Invalid email', content: { 'application/json': { schema: { '$ref': '#/components/schemas/JSendFail' } } } },
            '500': { description: 'Server error', content: { 'application/json': { schema: { '$ref': '#/components/schemas/JSendError' } } } },
          },
        },
      },
      '/api/auth/verify-code': {
        post: {
          tags: ['Auth'],
          summary: 'Verify OTP code and get JWT token',
          description: 'Verifies the 6-digit code, marks user as verified, returns JWT token',
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['email', 'code'],
                  properties: {
                    email: { type: 'string', format: 'email', example: 'user@example.com' },
                    code: { type: 'string', minLength: 6, maxLength: 6, example: '123456' },
                  },
                },
              },
            },
          },
          responses: {
            '200': { description: 'Verification successful', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { type: 'object', properties: { token: { type: 'string' }, user: { '$ref': '#/components/schemas/User' } } } } } } } },
            '400': { description: 'Invalid or expired code' },
            '404': { description: 'User not found' },
          },
        },
      },
      '/api/auth/me': {
        get: {
          tags: ['Auth'],
          summary: 'Get current authenticated user profile',
          security: [{ bearerAuth: [] }],
          responses: {
            '200': { description: 'User profile', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { '$ref': '#/components/schemas/User' } } } } } },
            '401': { description: 'Not authenticated' },
          },
        },
      },

      // ==================== USERS ====================
      '/api/users/profile': {
        put: {
          tags: ['Users'],
          summary: 'Update user profile',
          description: 'Update name, bio, location, and/or avatar image',
          security: [{ bearerAuth: [] }],
          requestBody: {
            content: {
              'multipart/form-data': {
                schema: {
                  type: 'object',
                  properties: {
                    name: { type: 'string', example: 'Jean-Luc Karangwa' },
                    bio: { type: 'string', example: 'Helping reunite lost items in Kigali' },
                    location: { type: 'string', example: 'Kigali, Rwanda' },
                    avatar: { type: 'string', format: 'binary', description: 'Profile image (JPEG/PNG/WebP, max 10MB)' },
                  },
                },
              },
            },
          },
          responses: {
            '200': { description: 'Profile updated', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { '$ref': '#/components/schemas/User' } } } } } },
            '401': { description: 'Not authenticated' },
          },
        },
      },
      '/api/users/stats': {
        get: {
          tags: ['Users'],
          summary: 'Get user statistics',
          description: 'Returns count of reported items, returned items, and claims made',
          security: [{ bearerAuth: [] }],
          responses: {
            '200': { description: 'User stats', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { type: 'object', properties: { reported: { type: 'integer', example: 12 }, returned: { type: 'integer', example: 8 }, claims: { type: 'integer', example: 3 } } } } } } } },
          },
        },
      },
      '/api/users/items': {
        get: {
          tags: ['Users'],
          summary: 'Get current user items',
          description: 'Returns all items reported by the authenticated user, optionally filtered by type',
          security: [{ bearerAuth: [] }],
          parameters: [
            { in: 'query', name: 'type', schema: { type: 'string', enum: ['LOST', 'FOUND'] }, description: 'Filter by item type' },
          ],
          responses: {
            '200': { description: 'List of user items', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { type: 'array', items: { '$ref': '#/components/schemas/Item' } } } } } } },
          },
        },
      },

      // ==================== ITEMS ====================
      '/api/items': {
        get: {
          tags: ['Items'],
          summary: 'List all items with filters and pagination',
          description: 'Public endpoint. Filter by type, category, search text, location radius. Paginated.',
          parameters: [
            { in: 'query', name: 'type', schema: { type: 'string', enum: ['LOST', 'FOUND'] }, description: 'Filter by LOST or FOUND' },
            { in: 'query', name: 'category', schema: { type: 'string', enum: ['ELECTRONICS', 'PERSONAL_ITEMS', 'DOCUMENTS', 'KEYS', 'OTHERS'] } },
            { in: 'query', name: 'search', schema: { type: 'string' }, description: 'Search in name and description' },
            { in: 'query', name: 'lat', schema: { type: 'number' }, description: 'Center latitude for radius search' },
            { in: 'query', name: 'lng', schema: { type: 'number' }, description: 'Center longitude for radius search' },
            { in: 'query', name: 'radius', schema: { type: 'number', default: 5 }, description: 'Radius in km' },
            { in: 'query', name: 'page', schema: { type: 'integer', default: 1 } },
            { in: 'query', name: 'limit', schema: { type: 'integer', default: 20 } },
          ],
          responses: {
            '200': { description: 'Paginated items', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { type: 'object', properties: { items: { type: 'array', items: { '$ref': '#/components/schemas/Item' } }, total: { type: 'integer' }, page: { type: 'integer' }, limit: { type: 'integer' } } } } } } } },
          },
        },
        post: {
          tags: ['Items'],
          summary: 'Report a lost or found item',
          description: 'Create a new item report with photos uploaded to Cloudinary',
          security: [{ bearerAuth: [] }],
          requestBody: {
            required: true,
            content: {
              'multipart/form-data': {
                schema: {
                  type: 'object',
                  required: ['type', 'name', 'description', 'category', 'latitude', 'longitude', 'locationName'],
                  properties: {
                    type: { type: 'string', enum: ['LOST', 'FOUND'] },
                    name: { type: 'string', example: 'Black Leather Wallet' },
                    description: { type: 'string', example: 'Found near Amahoro Stadium entrance' },
                    category: { type: 'string', enum: ['ELECTRONICS', 'PERSONAL_ITEMS', 'DOCUMENTS', 'KEYS', 'OTHERS'] },
                    latitude: { type: 'number', example: -1.9403 },
                    longitude: { type: 'number', example: 29.8739 },
                    locationName: { type: 'string', example: 'Remera, Kigali' },
                    reward: { type: 'number', example: 5000 },
                    contactPref: { type: 'string', enum: ['IN_APP', 'PHONE'], default: 'IN_APP' },
                    lostDate: { type: 'string', format: 'date', example: '2024-03-15' },
                    lostTime: { type: 'string', example: '14:30' },
                    photos: { type: 'array', items: { type: 'string', format: 'binary' }, description: 'Up to 5 images' },
                  },
                },
              },
            },
          },
          responses: {
            '201': { description: 'Item created', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { '$ref': '#/components/schemas/Item' } } } } } },
            '400': { description: 'Validation error' },
            '401': { description: 'Not authenticated' },
          },
        },
      },
      '/api/items/nearby': {
        get: {
          tags: ['Items'],
          summary: 'Get nearby items by coordinates',
          description: 'Returns active items within a radius (km) of the given coordinates',
          parameters: [
            { in: 'query', name: 'lat', required: true, schema: { type: 'number', example: -1.9403 }, description: 'Latitude' },
            { in: 'query', name: 'lng', required: true, schema: { type: 'number', example: 29.8739 }, description: 'Longitude' },
            { in: 'query', name: 'radius', schema: { type: 'number', default: 5 }, description: 'Radius in km' },
          ],
          responses: {
            '200': { description: 'Nearby items', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { type: 'array', items: { '$ref': '#/components/schemas/Item' } } } } } } },
            '400': { description: 'Missing lat/lng' },
          },
        },
      },
      '/api/items/{id}': {
        get: {
          tags: ['Items'],
          summary: 'Get item details by ID',
          description: 'Returns full item details including reporter info and claims count',
          parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string', format: 'uuid' } }],
          responses: {
            '200': { description: 'Item details', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { '$ref': '#/components/schemas/Item' } } } } } },
            '404': { description: 'Item not found' },
          },
        },
      },

      // ==================== CLAIMS ====================
      '/api/claims': {
        post: {
          tags: ['Claims'],
          summary: 'Submit a claim on an item',
          description: 'Claim ownership of a found item by providing hidden details. Sends push notification to item owner.',
          security: [{ bearerAuth: [] }],
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['itemId', 'hiddenDetail'],
                  properties: {
                    itemId: { type: 'string', format: 'uuid' },
                    hiddenDetail: { type: 'string', example: 'There is a small coffee stain inside the cash pocket' },
                    lastLocation: { type: 'string', example: 'Kigali Heights, Level 2' },
                    rewardConfirmed: { type: 'boolean', default: false },
                  },
                },
              },
            },
          },
          responses: {
            '201': { description: 'Claim submitted', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { '$ref': '#/components/schemas/Claim' } } } } } },
            '400': { description: 'Cannot claim own item or validation error' },
            '404': { description: 'Item not found or inactive' },
          },
        },
      },
      '/api/claims/mine': {
        get: {
          tags: ['Claims'],
          summary: 'Get my claims',
          description: 'Returns all claims made by the authenticated user',
          security: [{ bearerAuth: [] }],
          responses: {
            '200': { description: 'List of claims', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { type: 'array', items: { '$ref': '#/components/schemas/Claim' } } } } } } },
          },
        },
      },
      '/api/claims/{id}/respond': {
        patch: {
          tags: ['Claims'],
          summary: 'Approve or reject a claim',
          description: 'Only the item owner can respond. Approving resolves the item. Sends push notification to claimant.',
          security: [{ bearerAuth: [] }],
          parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string', format: 'uuid' } }],
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['status'],
                  properties: { status: { type: 'string', enum: ['APPROVED', 'REJECTED'] } },
                },
              },
            },
          },
          responses: {
            '200': { description: 'Claim updated' },
            '403': { description: 'Not authorized (not item owner)' },
            '404': { description: 'Claim not found' },
          },
        },
      },

      // ==================== MESSAGES ====================
      '/api/messages/conversations': {
        get: {
          tags: ['Messages'],
          summary: 'Get all chat conversations',
          description: 'Returns list of conversations with last message and unread status',
          security: [{ bearerAuth: [] }],
          responses: {
            '200': { description: 'Conversations list', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { type: 'array', items: { '$ref': '#/components/schemas/Conversation' } } } } } } },
          },
        },
      },
      '/api/messages/{partnerId}': {
        get: {
          tags: ['Messages'],
          summary: 'Get messages with a specific user',
          description: 'Returns all messages in a conversation and marks unread ones as read',
          security: [{ bearerAuth: [] }],
          parameters: [{ in: 'path', name: 'partnerId', required: true, schema: { type: 'string', format: 'uuid' }, description: 'The other user ID' }],
          responses: {
            '200': { description: 'Messages list', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { type: 'array', items: { '$ref': '#/components/schemas/Message' } } } } } } },
          },
        },
      },
      '/api/messages': {
        post: {
          tags: ['Messages'],
          summary: 'Send a message (REST fallback)',
          description: 'Send a message via REST API. For real-time, use Socket.IO send_message event instead.',
          security: [{ bearerAuth: [] }],
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['receiverId', 'content'],
                  properties: {
                    receiverId: { type: 'string', format: 'uuid' },
                    content: { type: 'string', example: 'Hi, I think I found your wallet!' },
                  },
                },
              },
            },
          },
          responses: {
            '201': { description: 'Message sent', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { '$ref': '#/components/schemas/Message' } } } } } },
          },
        },
      },

      // ==================== NOTIFICATIONS ====================
      '/api/notifications': {
        get: {
          tags: ['Notifications'],
          summary: 'Get user notifications',
          description: 'Returns last 50 notifications for the authenticated user',
          security: [{ bearerAuth: [] }],
          responses: {
            '200': { description: 'Notifications list', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { type: 'array', items: { '$ref': '#/components/schemas/Notification' } } } } } } },
          },
        },
      },
      '/api/notifications/{id}/read': {
        patch: {
          tags: ['Notifications'],
          summary: 'Mark a notification as read',
          security: [{ bearerAuth: [] }],
          parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string', format: 'uuid' } }],
          responses: {
            '200': { description: 'Marked as read' },
          },
        },
      },
      '/api/notifications/read-all': {
        patch: {
          tags: ['Notifications'],
          summary: 'Mark all notifications as read',
          security: [{ bearerAuth: [] }],
          responses: {
            '200': { description: 'All marked as read' },
          },
        },
      },
      '/api/notifications/fcm-token': {
        post: {
          tags: ['Notifications'],
          summary: 'Register FCM token for push notifications',
          description: 'Store the device FCM token to receive Firebase push notifications',
          security: [{ bearerAuth: [] }],
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['fcmToken'],
                  properties: { fcmToken: { type: 'string', example: 'dGhpcyBpcyBhIHRlc3QgdG9rZW4...' } },
                },
              },
            },
          },
          responses: {
            '200': { description: 'Token registered' },
            '400': { description: 'Missing fcmToken' },
          },
        },
      },

      // ==================== HEALTH ====================
      '/api/health': {
        get: {
          tags: ['Health'],
          summary: 'API health check',
          responses: {
            '200': { description: 'API is running', content: { 'application/json': { schema: { type: 'object', properties: { status: { type: 'string', example: 'success' }, data: { type: 'object', properties: { message: { type: 'string' }, timestamp: { type: 'string', format: 'date-time' } } } } } } } },
          },
        },
      },
    },
    tags: [
      { name: 'Auth', description: 'Email OTP authentication' },
      { name: 'Users', description: 'User profile management' },
      { name: 'Items', description: 'Lost & Found items CRUD' },
      { name: 'Claims', description: 'Item ownership claims' },
      { name: 'Messages', description: 'Chat messaging (REST + Socket.IO)' },
      { name: 'Notifications', description: 'Push notifications & FCM' },
      { name: 'Health', description: 'API status' },
    ],
  },
  apis: [],
};

export const swaggerSpec = swaggerJsdoc(options);
