// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title ERC2771Context
 * @dev Abstract contract that provides meta-transaction support
 * This is a simplified implementation for demonstration purposes
 */
abstract contract ERC2771Context {
    address private _trustedForwarder;

    constructor(address trustedForwarder) {
        _trustedForwarder = trustedForwarder;
    }

    /**
     * @dev Returns the trusted forwarder address
     */
    function getTrustedForwarder() public view returns (address) {
        return _trustedForwarder;
    }

    /**
     * @dev Check if the caller is the trusted forwarder
     */
    function isTrustedForwarder(address forwarder) public view returns (bool) {
        return forwarder == _trustedForwarder;
    }

    /**
     * @dev Get the current sender (either direct caller or meta-transaction sender)
     */
    function _msgSender() internal view returns (address) {
        if (isTrustedForwarder(msg.sender)) {
            // If called by trusted forwarder, extract the real sender from calldata
            // This is a simplified implementation for demo purposes
            // In production, you would use a proper ERC2771 library
            return address(uint160(uint256(bytes32(msg.data[msg.data.length - 20:]))));
        }
        return msg.sender;
    }

    /**
     * @dev Get the current data (either direct call data or meta-transaction data)
     */
    function _msgData() internal view returns (bytes calldata) {
        if (isTrustedForwarder(msg.sender)) {
            // If called by trusted forwarder, return the original data
            // This is a simplified implementation for demo purposes
            return msg.data[:msg.data.length - 20];
        }
        return msg.data;
    }
}
