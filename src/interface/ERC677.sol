// SPDX-License-Identifier: MIT
pragma solidity 0.4.16;

import {linkERC20} from "./linkERC20.sol";

/**
 * @title ERC677
 * @author Kevin
 * @dev Simper version of ERC677
 * @dev see https://github.com/ethereum/EIPs/issues/677
 */
contract ERC677 is linkERC20 {
    /*//////////////////////////////////////////////////////////////
                             EVENTS
    //////////////////////////////////////////////////////////////*/
    event Transfer(
        address indexed from,
        address indexed to,
        uint256 value,
        bytes data
    );
    /*//////////////////////////////////////////////////////////////
                             FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    function transferAndCall(
        address to,
        uint256 value,
        bytes data
    ) returns (bool success);
}
