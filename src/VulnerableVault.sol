// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {ILinkToken} from "./Vault.sol";

/**
 * @title VulnerableVault
 * @notice Intentionally vulnerable: onTokenTransfer has no msg.sender check.
 * @dev Anyone can call onTokenTransfer directly and credit themselves a
 *      deposit without sending any tokens. For study only. Do not deploy.
 */
contract VulnerableVault {
    mapping(address => uint256) public deposits;
    ILinkToken public immutable i_linkToken;

    constructor(address _linkTokenAddress) {
        i_linkToken = ILinkToken(_linkTokenAddress);
    }

    function onTokenTransfer(
        address _sender,
        uint256 _value,
        bytes calldata
    ) external {
        // BUG: no check that msg.sender is the LINK token contract.
        deposits[_sender] += _value;
    }

    function withdraw(uint256 _value) external {
        deposits[msg.sender] -= _value;
        bool success = i_linkToken.transfer(msg.sender, _value);
        require(success, "transfer failed");
    }
}
