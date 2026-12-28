// SPDX-License-Identifier: MIT
pragma solidity 0.4.16;

/**
 * @title ERC677Receiver
 * @author Kevin
 * @dev see https://github.com/ethereum/EIPs/issues/677
 */
contract ERC677Receiver {
    /*//////////////////////////////////////////////////////////////
                             FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    function onTokenTransfer(address _sender, uint256 _value, bytes _data);
}
