// SPDX-License-Identifier: MIT
pragma solidity 0.4.16;

import {linkSafeMath} from "../../src/math/linkSafeMath.sol";

/**
 * @title SafeMathHarness
 * @author Kevin
 * @notice Wrapper of linkSafeMath library
 */
contract SafeMathHarness {
    using linkSafeMath for uint256;

    /*//////////////////////////////////////////////////////////////
                             FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    function add(uint256 a, uint256 b) public constant returns (uint256) {
        return a.add(b);
    }
    function sub(uint256 a, uint256 b) public constant returns (uint256) {
        return a.sub(b);
    }
    function mul(uint256 a, uint256 b) public constant returns (uint256) {
        return a.mul(b);
    }
    function div(uint256 a, uint256 b) public constant returns (uint256) {
        return a.div(b);
    }
}
