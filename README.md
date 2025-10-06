# Meta-Transaction Testing with MinimalForwarder and Destino

This project demonstrates meta-transactions using OpenZeppelin's MinimalForwarder (EIP712) and a custom Destino contract (ERC2771Context) with Anvil accounts.

## Project Structure

```
├── sc/                          # Solidity contracts
│   ├── src/
│   │   ├── MinimalForwarder.sol # EIP712 meta-transaction forwarder
│   │   └── Destino.sol          # ERC2771Context contract
│   ├── script/
│   │   └── Deploy.s.sol         # Deployment script
│   └── test/
│       └── MinimalForwarder.t.sol # Solidity tests
└── ts/                          # TypeScript testing
    ├── meta-transaction-demo.ts # Main demo program
    ├── contract-addresses.json  # Deployed contract addresses
    └── package.json             # Dependencies
```

## Contracts

### MinimalForwarder
- Implements EIP-712 for meta-transactions
- Allows users to send transactions without paying gas fees
- Uses a relayer to execute transactions on behalf of users

### Destino
- Implements ERC2771Context for meta-transaction support
- Provides deposit, withdraw, and transfer functionality
- Can receive meta-transactions through a trusted forwarder

## Setup Instructions

### 1. Start Anvil
```bash
# In a separate terminal
anvil
```

### 2. Install Dependencies
```bash
cd ts
npm install
```

### 3. Run Solidity Tests
```bash
cd sc
forge test
```

### 4. Run TypeScript Demo
```bash
cd ts
npm run demo
```

## Anvil Accounts Used

The project uses the first 5 Anvil default accounts:

1. **User 1**: `0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266`
2. **Relayer**: `0x70997970C51812dc3A010C7d01b50e0d17dc79C8`
3. **User 2**: `0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC`
4. **User 3**: `0x90F79bf6EB2c4f870365E785982E1f101E9b3526`
5. **User 4**: `0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65`

## Testing Features

### Solidity Tests (`sc/test/MinimalForwarder.t.sol`)
- Direct transaction testing
- Meta-transaction testing
- EIP-712 signature verification
- Error handling and edge cases

### TypeScript Demo (`ts/meta-transaction-demo.ts`)
- Meta-transaction demonstration with relayer
- User signature verification
- Relayer execution simulation
- Complete workflow demonstration

## Key Features Tested

1. **Direct Transactions**
   - Deposit ETH to Destino contract
   - Withdraw ETH from contract
   - Transfer between users

2. **Meta-Transactions**
   - Execute transactions without paying gas
   - Signature verification
   - Nonce management
   - Relayer execution

3. **ERC2771Context**
   - Proper sender identification
   - Meta-transaction context handling
   - Trusted forwarder integration

## Running the Tests

### Solidity Tests
```bash
cd sc
forge test -vvv
```

### TypeScript Demo
```bash
cd ts
npm run demo
```

## Expected Output

The TypeScript tests will show:
- Contract deployment
- Direct transaction testing
- Meta-transaction testing
- Balance verification
- Sender identification

## Notes

- This is a demonstration project
- In production, use proper contract deployment
- Ensure proper security measures for meta-transactions
- Test thoroughly before mainnet deployment

## Git Setup

To initialize git and push to codecrypto-academy:

```bash
./git-setup.sh
```

This script will:
1. Check if GitHub CLI (`gh`) is installed and authenticated
2. Initialize git repository (if not already initialized)
3. Create a `.gitignore` file with appropriate exclusions
4. Add all files and create an initial commit
5. **Automatically create the repository** on GitHub in the codecrypto-academy organization
6. Add the remote repository
7. Push to GitHub automatically

**Prerequisites**:
- GitHub CLI must be installed: `brew install gh`
- You must have permission to create repositories in the `codecrypto-academy` organization

The script handles everything automatically - no manual repository creation needed!

## Dependencies

- **Solidity**: OpenZeppelin contracts
- **TypeScript**: ethers.js v6
- **Testing**: Foundry (Solidity), tsx (TypeScript)
- **Network**: Anvil (local development)
