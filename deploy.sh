#!/bin/bash

echo "🚀 Deploying contracts to Anvil..."

# Deploy contracts
cd sc
PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast

# Extract addresses from the output and create contract-addresses.json
echo "📝 Creating contract-addresses.json..."

# Get the latest deployment addresses from broadcast logs
FORWARDER=$(jq -r '.transactions[0].contractAddress' broadcast/Deploy.s.sol/31337/run-latest.json)
DESTINO=$(jq -r '.transactions[1].contractAddress' broadcast/Deploy.s.sol/31337/run-latest.json)

# Create the JSON file
cat > ../ts/contract-addresses.json << EOF
{
  "forwarder": "$FORWARDER",
  "destino": "$DESTINO"
}
EOF

echo "✅ Contract addresses saved to ts/contract-addresses.json"
echo "📋 Forwarder: $FORWARDER"
echo "📋 Destino: $DESTINO"
echo ""
echo "🎯 Ready to run demo: cd ts && npm run demo"
