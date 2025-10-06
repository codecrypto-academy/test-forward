// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import "../src/MinimalForwarder.sol";
import "../src/Destino.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console.log("Deploying contracts with account:", deployer);
        console.log("Account balance:", deployer.balance);
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy MinimalForwarder
        MinimalForwarder forwarder = new MinimalForwarder();
        console.log("MinimalForwarder deployed at:", address(forwarder));
        
        // Deploy Destino with MinimalForwarder as trusted forwarder
        Destino destino = new Destino(address(forwarder));
        console.log("Destino deployed at:", address(destino));
        
        vm.stopBroadcast();
        
        // Display addresses for manual copying
        console.log("\n=== CONTRACT ADDRESSES ===");
        console.log("MinimalForwarder:", address(forwarder));
        console.log("Destino:", address(destino));
        console.log("\n=== COPY THIS TO ts/contract-addresses.json ===");
        console.log("{");
        console.log('  "forwarder": "', vm.toString(address(forwarder)), '",');
        console.log('  "destino": "', vm.toString(address(destino)), '"');
        console.log("}");
        console.log("===============================================");
    }
}
