# 🌱 Organic Farming Proof Smart Contract

A blockchain-based certification and tracking system for organic farms built on the Stacks blockchain using Clarity smart contracts.

## 🚀 Overview

The Organic Farming Proof smart contract enables transparent, immutable tracking of organic farming certifications. It provides a complete system for farm registration, certifier management, inspection processes, and certificate issuance with built-in validation and expiration handling.

## ✨ Key Features

- 🏭 **Farm Registration**: Register farms with detailed information including location, size, and crop types
- 👨‍🌾 **Certifier Management**: Stake-based certifier registration with reputation tracking
- 🔍 **Farm Inspections**: Comprehensive inspection system with scoring across multiple criteria
- 📜 **Certificate Issuance**: Time-limited certificates with grades and detailed reports
- ✅ **Certificate Validation**: Real-time certificate validity checking
- 🔐 **Stake-Based Security**: Certifiers must stake STX tokens to participate

## 📋 Contract Functions

### Farm Management

#### `register-farm`
```clarity
(register-farm (name (string-ascii 64)) (location (string-ascii 128)) (size-acres uint) (crop-types (list 10 (string-ascii 32))))
```
Registers a new farm in the system.

#### `get-farm`
```clarity
(get-farm (farm-id uint))
```
Retrieves farm information by ID.

#### `update-farm-status`
```clarity
(update-farm-status (farm-id uint) (is-active bool))
```
Allows farm owner to activate/deactivate their farm.

### Certifier Management

#### `register-certifier`
```clarity
(register-certifier (name (string-ascii 64)) (license-number (string-ascii 32)))
```
Registers a new certifier with required STX stake (1,000,000 µSTX).

#### `get-certifier`
```clarity
(get-certifier (certifier principal))
```
Retrieves certifier information.

#### `deactivate-certifier`
```clarity
(deactivate-certifier)
```
Deactivates a certifier account.

#### `withdraw-certifier-stake`
```clarity
(withdraw-certifier-stake)
```
Withdraws stake after deactivation.

### Inspection System

#### `conduct-inspection`
```clarity
(conduct-inspection (farm-id uint) (soil-health uint) (water-quality uint) (pest-management uint) (biodiversity uint) (notes (string-ascii 512)) (photos-hash (string-ascii 64)))
```
Conducts a farm inspection with scores (0-100) across four criteria:
- **Soil Health**: Organic matter content, pH levels, nutrient availability
- **Water Quality**: Contamination levels, source protection
- **Pest Management**: Natural pest control methods, chemical residue testing
- **Biodiversity**: Species diversity, habitat preservation

### Certificate Management

#### `issue-certificate`
```clarity
(issue-certificate (farm-id uint) (cert-type (string-ascii 32)) (inspection-report (string-ascii 256)) (grade (string-ascii 8)))
```
Issues a certificate valid for 52,560 blocks (~1 year).

#### `get-certificate`
```clarity
(get-certificate (cert-id uint))
```
Retrieves certificate details.

#### `is-certificate-valid`
```clarity
(is-certificate-valid (cert-id uint))
```
Checks if a certificate is active and not expired.

#### `revoke-certificate`
```clarity
(revoke-certificate (cert-id uint))
```
Revokes a certificate (certifier only).

### Query Functions

#### `get-farm-certifications`
```clarity
(get-farm-certifications (farm-id uint))
```
Returns all certificate IDs for a farm.

#### `get-farm-valid-certs`
```clarity
(get-farm-valid-certs (farm-id uint))
```
Returns only valid (active & non-expired) certificate IDs for a farm.

#### `get-farm-inspections`
```clarity
(get-farm-inspections (farm-id uint))
```
Returns all inspection IDs for a farm.

## 🛠 Usage Examples

### 1. Register a Farm
```bash
clarinet console
(contract-call? .Organic-Farming-Proof register-farm "Green Valley Farm" "California, USA" u100 (list "tomatoes" "carrots" "lettuce"))
```

### 2. Register as a Certifier (requires 1M µSTX)
```bash
(contract-call? .Organic-Farming-Proof register-certifier "USDA Organic Inspector" "CERT-12345")
```

### 3. Conduct an Inspection
```bash
(contract-call? .Organic-Farming-Proof conduct-inspection u1 u85 u92 u78 u88 "All organic standards met. Minor improvements needed in pest management." "ipfs://Qm...")
```

### 4. Issue a Certificate
```bash
(contract-call? .Organic-Farming-Proof issue-certificate u1 "USDA Organic" "Farm meets all organic certification requirements" "A")
```

### 5. Check Certificate Validity
```bash
(contract-call? .Organic-Farming-Proof is-certificate-valid u1)
```


### Installation
```bash
# Clone the repository
git clone https://github.com/your-username/Organic-Farming-Proof.git
cd Organic-Farming-Proof

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Testing
```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/Organic-Farming-Proof.test.ts
```

## 📊 Contract Constants

- **MIN_CERTIFIER_STAKE**: 1,000,000 µSTX (required stake for certifiers)
- **CERT_DURATION_BLOCKS**: 52,560 blocks (~1 year certificate validity)

## 🚨 Error Codes

- `u100` - ERR_UNAUTHORIZED: Insufficient permissions
- `u101` - ERR_NOT_FOUND: Resource not found
- `u102` - ERR_ALREADY_EXISTS: Resource already exists
- `u103` - ERR_INVALID_PARAMS: Invalid parameters provided
- `u104` - ERR_EXPIRED_CERT: Certificate has expired
- `u105` - ERR_INSUFFICIENT_STAKE: Not enough STX staked
- `u106` - ERR_INVALID_STATUS: Invalid status transition

## 🎯 Use Cases

### For Farmers 👨‍🌾
- Register farms and track certification status
- Maintain transparent records of organic practices
- Provide verifiable proof of organic certification to buyers
- Monitor inspection history and improvements

### For Certifiers 🔍
- Conduct standardized inspections with immutable records
- Issue and manage organic certificates
- Build reputation through transparent certification processes
- Earn fees for certification services

### For Consumers & Retailers 🛒
- Verify organic certification authenticity
- Access detailed farm and inspection information
- Track supply chain transparency
- Make informed purchasing decisions

## 🔗 Integration

The contract can be integrated with:
- Supply chain management systems
- E-commerce platforms for organic products
- Mobile apps for consumers
- IoT devices for automated data collection
- IPFS for storing inspection photos and documents

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Stacks Foundation for the blockchain infrastructure
- Clarity language development team
- Organic farming community for requirements and feedback

---

**Built with 💚 for sustainable agriculture and blockchain transparency**

# Organic Farming Proof

