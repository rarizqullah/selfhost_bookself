#!/usr/bin/env node

import crypto from 'crypto';

// JWT Secret yang sudah di-generate
const JWT_SECRET = '85559438d43c1365816d899dc9b3b1efc76cfb17e1bb1550c53182c687bb0317';

// Base64 encode function
function base64url(source) {
  // Encode in classical base64
  let encodedSource = Buffer.from(source).toString('base64');
  
  // Remove padding equal signs
  encodedSource = encodedSource.replace(/=+$/, '');
  
  // Replace characters according to base64url specifications
  encodedSource = encodedSource.replace(/\+/g, '-');
  encodedSource = encodedSource.replace(/\//g, '_');
  
  return encodedSource;
}

// Generate JWT token
function generateJWT(payload, secret) {
  const header = {
    alg: 'HS256',
    typ: 'JWT'
  };
  
  const encodedHeader = base64url(JSON.stringify(header));
  const encodedPayload = base64url(JSON.stringify(payload));
  
  const signature = crypto
    .createHmac('sha256', secret)
    .update(encodedHeader + '.' + encodedPayload)
    .digest('base64');
  
  const encodedSignature = signature.replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
  
  return encodedHeader + '.' + encodedPayload + '.' + encodedSignature;
}

// Generate ANON_KEY
const anonPayload = {
  iss: 'supabase',
  ref: 'localhost',
  role: 'anon',
  iat: Math.floor(Date.now() / 1000),
  exp: Math.floor(Date.now() / 1000) + (10 * 365 * 24 * 60 * 60) // 10 years
};

// Generate SERVICE_ROLE_KEY
const serviceRolePayload = {
  iss: 'supabase',
  ref: 'localhost',
  role: 'service_role',
  iat: Math.floor(Date.now() / 1000),
  exp: Math.floor(Date.now() / 1000) + (10 * 365 * 24 * 60 * 60) // 10 years
};

const ANON_KEY = generateJWT(anonPayload, JWT_SECRET);
const SERVICE_ROLE_KEY = generateJWT(serviceRolePayload, JWT_SECRET);

console.log('JWT_SECRET=' + JWT_SECRET);
console.log('ANON_KEY=' + ANON_KEY);
console.log('SERVICE_ROLE_KEY=' + SERVICE_ROLE_KEY);
