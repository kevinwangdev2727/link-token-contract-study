// SPDX-License-Identifier: MIT
pragma solidity 0.4.16;

import {linkERC20Basic} from "../interface/linkERC20Basic.sol";
import {linkSafeMath} from "../math/linkSafeMath.sol";

/**
 * @title Basic Token
 * @author Kevin
 * @dev Basic version of StandardToken, with no allowances.
 */
contract linkBasicToken is linkERC20Basic {
    using linkSafeMath for uint256;

    /*//////////////////////////////////////////////////////////////
                             STATE VARIABLES
    //////////////////////////////////////////////////////////////*/
    mapping(address => uint256) balances;

    /**
     * @author Kevin
     * @dev transfer token for a specified address
     * @param _to The address to transfer to.
     * @param _value The amount to be transfered.
     */
    function transfer(address _to, uint256 _value) returns (bool) {
        balances[msg.sender] = balances[msg.sender].sub(_value);
        balances[_to] = balances[_to].add(_value);
        Transfer(msg.sender, _to, _value);
        return true;
    }

    /**
     * @author Kevin
     * @param _owner The address to query the balance of.
     * @return An uint256 representing the amount owned by the passed address.
     */
    function balanceOf(address _owner) constant returns (uint256 balance) {
        return balances[_owner];
    }
}
