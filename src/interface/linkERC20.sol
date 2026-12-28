// SPDX-License-Identifier: MIT
pragma solidity 0.4.16;

import {linkERC20Basic} from "./linkERC20Basic.sol";

/**
 * @title ERC20 interface
 * @author Kevin
 * @dev see https://github.com/ethereum/EIPs/issues/20
 */
contract linkERC20 is linkERC20Basic {
    /*//////////////////////////////////////////////////////////////
                             EVENTS
    //////////////////////////////////////////////////////////////*/
    event Approval(
        address indexed owner,
        address indexed spender,
        uint256 value
    );
    /*//////////////////////////////////////////////////////////////
                             FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    function allowance(
        address owner,
        address spender
    ) constant returns (uint256);
    function transferFrom(
        address from,
        address to,
        uint256 value
    ) returns (bool);
    function approve(address spender, uint256 value) returns (bool);
}
