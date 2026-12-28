// SPDX-License-Identifier: MIT
pragma solidity 0.4.16;

/**
 * @title ERC20Basic
 * @author Kevin
 * @dev Simpler version of ERC20 interface
 * @dev see https://github.com/ethereum/EIPS/issues/179
 */
contract linkERC20Basic {
    /*//////////////////////////////////////////////////////////////
                             STATE VARIABLES
    //////////////////////////////////////////////////////////////*/
    uint256 public totalSupply;
    /*//////////////////////////////////////////////////////////////
                             EVENTS
    //////////////////////////////////////////////////////////////*/
    event Transfer(address indexed from, address indexed to, uint256 value);
    /*//////////////////////////////////////////////////////////////
                             FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    function balanceOf(address who) constant returns (uint256);
    function transfer(address to, uint256 value) returns (bool);
}
