// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {ILinkToken} from "./Vault.sol";

/**
 * @title ReentrantVault
 * @notice Intentionally vulnerable: withdraw pays out before updating state.
 * @dev The payout uses transferAndCall, so the receiver gets an
 *      onTokenTransfer callback while deposits[msg.sender] still holds
 *      the old value. The receiver can re-enter withdraw and get paid
 *      again. For study only. Do not deploy.
 */
contract ReentrantVault {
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
        require(msg.sender == address(i_linkToken), "not link token");
        deposits[_sender] += _value;
    }

    function withdraw(uint256 _value) external {
        require(deposits[msg.sender] >= _value, "insufficient deposit");

        // BUG: interaction before effect. The callback fires while the
        // deposit record is still untouched.
        bool success = i_linkToken.transferAndCall(msg.sender, _value, "");
        require(success, "transfer failed");

        deposits[msg.sender] = 0;
    }
}
