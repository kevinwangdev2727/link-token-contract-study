// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";

interface ISafeMathHarness {
    function add(uint256 a, uint256 b) external pure returns (uint256);
    function sub(uint256 a, uint256 b) external pure returns (uint256);
    function mul(uint256 a, uint256 b) external pure returns (uint256);
    function div(uint256 a, uint256 b) external pure returns (uint256);
}

contract LinkSafeMathTest is Test {
    ISafeMathHarness harness;

    function setUp() public {
        harness = ISafeMathHarness(
            deployCode("SafeMathHarness.sol:SafeMathHarness")
        );
    }

    /*//////////////////////////////////////////////////////////////
                                ADD
    //////////////////////////////////////////////////////////////*/
    function testAdd() public view {
        assertEq(harness.add(2, 3), 5);
        assertEq(harness.add(0, 0), 0);
        assertEq(harness.add(type(uint256).max, 0), type(uint256).max);
    }

    function testAddOverflowReverts() public {
        vm.expectRevert();
        harness.add(type(uint256).max, 1);
    }

    function testFuzzAdd(uint256 a, uint256 b) public {
        if (a > type(uint256).max - b) {
            vm.expectRevert();
            harness.add(a, b);
        } else {
            assertEq(harness.add(a, b), a + b);
        }
    }

    /*//////////////////////////////////////////////////////////////
                                SUB
    //////////////////////////////////////////////////////////////*/
    function testSub() public view {
        assertEq(harness.sub(5, 3), 2);
        assertEq(harness.sub(5, 5), 0);
    }

    function testSubUnderflowReverts() public {
        vm.expectRevert();
        harness.sub(3, 5);
    }

    function testFuzzSub(uint256 a, uint256 b) public {
        if (b > a) {
            vm.expectRevert();
            harness.sub(a, b);
        } else {
            assertEq(harness.sub(a, b), a - b);
        }
    }

    /*//////////////////////////////////////////////////////////////
                                MUL
    //////////////////////////////////////////////////////////////*/
    function testMul() public view {
        assertEq(harness.mul(3, 4), 12);
        assertEq(harness.mul(0, type(uint256).max), 0);
        assertEq(harness.mul(1, type(uint256).max), type(uint256).max);
    }

    function testMulOverflowReverts() public {
        vm.expectRevert();
        harness.mul(type(uint256).max, 2);
    }

    /// forge-config: default.fuzz.runs = 10000
    function testFuzzMul(uint256 a, uint256 b) public {
        if (a != 0 && b > type(uint256).max / a) {
            vm.expectRevert();
            harness.mul(a, b);
        } else {
            assertEq(harness.mul(a, b), a * b);
        }
    }

    /*//////////////////////////////////////////////////////////////
                                DIV
    //////////////////////////////////////////////////////////////*/
    function testDiv() public view {
        assertEq(harness.div(10, 3), 3);
        assertEq(harness.div(0, 5), 0);
    }

    function testDivByZeroReverts() public {
        vm.expectRevert();
        harness.div(10, 0);
    }

    function testFuzzDiv(uint256 a, uint256 b) public {
        if (b == 0) {
            vm.expectRevert();
            harness.div(a, b);
        } else {
            assertEq(harness.div(a, b), a / b);
        }
    }
}
