// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Test.sol";
import "../src/MinimalForwarder.sol";
import "../src/Destino.sol";

contract MinimalForwarderTest is Test {
    MinimalForwarder public forwarder;
    Destino public destino;
    
    address public user1 = address(0x1);
    address public user2 = address(0x2);
    address public relayer = address(0x3);
    
    uint256 public constant INITIAL_BALANCE = 10 ether;

    function setUp() public {
        // Deploy MinimalForwarder
        forwarder = new MinimalForwarder();
        
        // Deploy Destino with MinimalForwarder as trusted forwarder
        destino = new Destino(address(forwarder));
        
        // Fund test accounts
        vm.deal(user1, INITIAL_BALANCE);
        vm.deal(user2, INITIAL_BALANCE);
        vm.deal(relayer, INITIAL_BALANCE);
    }

    function testForwarderDeployment() public {
        assertTrue(address(forwarder) != address(0));
        assertTrue(address(destino) != address(0));
    }

    function testDirectDeposit() public {
        vm.startPrank(user1);
        
        uint256 depositAmount = 1 ether;
        destino.deposit{value: depositAmount}();
        
        assertEq(destino.getBalance(user1), depositAmount);
        assertEq(destino.totalSupply(), depositAmount);
        
        vm.stopPrank();
    }

    function testDirectWithdraw() public {
        vm.startPrank(user1);
        
        uint256 depositAmount = 2 ether;
        destino.deposit{value: depositAmount}();
        
        uint256 withdrawAmount = 1 ether;
        destino.withdraw(withdrawAmount);
        
        assertEq(destino.getBalance(user1), depositAmount - withdrawAmount);
        assertEq(destino.totalSupply(), depositAmount - withdrawAmount);
        
        vm.stopPrank();
    }

    function testDirectTransfer() public {
        vm.startPrank(user1);
        
        uint256 depositAmount = 2 ether;
        destino.deposit{value: depositAmount}();
        
        uint256 transferAmount = 1 ether;
        destino.transfer(user2, transferAmount);
        
        assertEq(destino.getBalance(user1), depositAmount - transferAmount);
        assertEq(destino.getBalance(user2), transferAmount);
        assertEq(destino.totalSupply(), depositAmount);
        
        vm.stopPrank();
    }

    function testMetaTransactionDeposit() public {
        // Create a meta-transaction for deposit
        uint256 depositAmount = 1 ether;
        bytes memory data = abi.encodeWithSelector(destino.deposit.selector);
        
        // Create and execute meta-transaction
        MinimalForwarder.ForwardRequest memory req = MinimalForwarder.ForwardRequest({
            from: user1,
            to: address(destino),
            value: depositAmount,
            gas: 100000,
            nonce: forwarder.getNonce(user1),
            data: data
        });
        
        bytes32 digest = forwarder.getTypedDataHash(req);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(1, digest); // user1 private key
        
        vm.startPrank(relayer);
        forwarder.execute{value: depositAmount}(req, abi.encodePacked(r, s, v));
        vm.stopPrank();
        
        assertEq(destino.getBalance(user1), depositAmount);
        assertEq(destino.totalSupply(), depositAmount);
    }

    function testMetaTransactionWithdraw() public {
        // First deposit directly
        vm.startPrank(user1);
        uint256 depositAmount = 2 ether;
        destino.deposit{value: depositAmount}();
        vm.stopPrank();
        
        // Now withdraw via meta-transaction
        uint256 withdrawAmount = 1 ether;
        bytes memory data = abi.encodeWithSelector(destino.withdraw.selector, withdrawAmount);
        
        MinimalForwarder.ForwardRequest memory req = MinimalForwarder.ForwardRequest({
            from: user1,
            to: address(destino),
            value: 0,
            gas: 100000,
            nonce: forwarder.getNonce(user1),
            data: data
        });
        
        bytes32 digest = forwarder.getTypedDataHash(req);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(1, digest);
        
        vm.startPrank(relayer);
        forwarder.execute(req, abi.encodePacked(r, s, v));
        vm.stopPrank();
        
        assertEq(destino.getBalance(user1), depositAmount - withdrawAmount);
        assertEq(destino.totalSupply(), depositAmount - withdrawAmount);
    }

    function testMetaTransactionTransfer() public {
        // First deposit directly
        vm.startPrank(user1);
        uint256 depositAmount = 2 ether;
        destino.deposit{value: depositAmount}();
        vm.stopPrank();
        
        // Now transfer via meta-transaction
        uint256 transferAmount = 1 ether;
        bytes memory data = abi.encodeWithSelector(destino.transfer.selector, user2, transferAmount);
        
        MinimalForwarder.ForwardRequest memory req = MinimalForwarder.ForwardRequest({
            from: user1,
            to: address(destino),
            value: 0,
            gas: 100000,
            nonce: forwarder.getNonce(user1),
            data: data
        });
        
        bytes32 digest = forwarder.getTypedDataHash(req);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(1, digest);
        
        vm.startPrank(relayer);
        forwarder.execute(req, abi.encodePacked(r, s, v));
        vm.stopPrank();
        
        assertEq(destino.getBalance(user1), depositAmount - transferAmount);
        assertEq(destino.getBalance(user2), transferAmount);
        assertEq(destino.totalSupply(), depositAmount);
    }

    function testGetCurrentSender() public {
        vm.startPrank(user1);
        assertEq(destino.getCurrentSender(), user1);
        vm.stopPrank();
    }

    function testRevertInsufficientBalance() public {
        vm.startPrank(user1);
        
        uint256 depositAmount = 1 ether;
        destino.deposit{value: depositAmount}();
        
        vm.expectRevert("Insufficient balance");
        destino.withdraw(depositAmount + 1);
        
        vm.stopPrank();
    }

    function testRevertZeroAmount() public {
        vm.startPrank(user1);
        
        vm.expectRevert("Amount must be greater than 0");
        destino.deposit{value: 0}();
        
        vm.stopPrank();
    }
}
