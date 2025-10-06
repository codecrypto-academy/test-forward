// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/console.sol";
import "./ERC2771Context.sol";

/**
 * @title Destino
 * @dev A contract that inherits from ERC2771Context for meta-transactions
 * This contract can receive meta-transactions through a trusted forwarder
 */
contract Destino is ERC2771Context {
    mapping(address => uint256) public balances;
    uint256 public totalSupply;
    
    event Deposit(address indexed user, uint256 amount);
    event Withdraw(address indexed user, uint256 amount);
    event Transfer(address indexed from, address indexed to, uint256 amount);

    constructor(address _trustedForwarder) ERC2771Context(_trustedForwarder) {
        // Constructor calls parent ERC2771Context constructor
    }

    /**
     * @dev Deposit function that can be called via meta-transaction
     */
    function deposit() external payable {
        require(msg.value > 0, "Amount must be greater than 0");
        
        address sender = _msgSender();
        balances[sender] += msg.value;
        totalSupply += msg.value;
        
        emit Deposit(sender, msg.value);
    }

    /**
     * @dev Withdraw function that can be called via meta-transaction
     */
    function withdraw(uint256 amount) external {
        address sender = _msgSender();
        require(balances[sender] >= amount, "Insufficient balance");
        
        balances[sender] -= amount;
        totalSupply -= amount;
        
        (bool success, ) = sender.call{value: amount}("");
        require(success, "Transfer failed");
        
        emit Withdraw(sender, amount);
    }

    /**
     * @dev Transfer function that can be called via meta-transaction
     */
    function transfer(address to, uint256 amount) external {
        address sender = _msgSender();
        require(balances[sender] >= amount, "Insufficient balance");
        require(to != address(0), "Cannot transfer to zero address");
        
        balances[sender] -= amount;
        balances[to] += amount;
        
        emit Transfer(sender, to, amount);
    }

    /**
     * @dev Get balance of a user
     */
    function getBalance(address user) external view returns (uint256) {
        return balances[user];
    }

    /**
     * @dev Get the current msg.sender (either direct caller or meta-transaction sender)
     */
    function getCurrentSender() external view returns (address) {
        return _msgSender();
    }

    /**
     * @dev Get the trusted forwarder address
     */
    function getTrustedForwarderAddress() public view returns (address) {
        return getTrustedForwarder();
    }
}
