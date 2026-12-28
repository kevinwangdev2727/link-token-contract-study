// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";

interface ILinkToken {
    function totalSupply() external view returns (uint256);
    function name() external view returns (string memory);
    function decimals() external view returns (uint8);
    function symbol() external view returns (string memory);
    function balanceOf(address owner) external view returns (uint256);
    function transfer(address to, uint256 value) external returns (bool);
    function approve(address spender, uint256 value) external returns (bool);
    function allowance(
        address owner,
        address spender
    ) external view returns (uint256);
    function transferFrom(
        address from,
        address to,
        uint256 value
    ) external returns (bool);
    function transferAndCall(
        address to,
        uint256 value,
        bytes memory data
    ) external returns (bool);
}

contract LinkTokenTest is Test {
    address public USER = makeAddr("user");
    uint256 public constant AMOUNT = 100 ether; // 100 LINK

    ILinkToken harness;

    function setUp() public {
        harness = ILinkToken(deployCode("LinkToken.sol:LinkToken"));
    }

    /*//////////////////////////////////////////////////////////////
                             CHECK METADATA
    //////////////////////////////////////////////////////////////*/
    function testCheckMetadata() public view {
        assertEq(harness.totalSupply(), 10 ** 27);
        assertEq(harness.name(), "ChainLink Token");
        assertEq(harness.decimals(), 18);
        assertEq(harness.symbol(), "LINK");
    }
    function testDeployerBalance() public view {
        assertEq(harness.balanceOf(address(this)), harness.totalSupply());
    }
    function testTransferUpdatesBalances() public {
        harness.transfer(USER, AMOUNT);
        assertEq(harness.balanceOf(USER), AMOUNT);
        assertEq(
            harness.balanceOf(address(this)),
            harness.totalSupply() - AMOUNT
        );
    }
    function testTransferMoreThanBalanceReverts() public {
        uint256 tooMuch = harness.totalSupply() + AMOUNT;

        vm.expectRevert();
        harness.transfer(USER, tooMuch);
    }
    function testTransferToZeroAddressReverts() public {
        vm.expectRevert();
        harness.transfer(address(0), AMOUNT);
    }
    function testTransferToTokenItselfReverts() public {
        vm.expectRevert();
        harness.transfer(address(harness), AMOUNT);
    }
    function testApproveSetsAllowance() public {
        harness.approve(USER, AMOUNT);
        assertEq(harness.allowance(address(this), USER), AMOUNT);
    }
    function testTransferFromSpendsAllowance() public {
        harness.approve(USER, AMOUNT);
        vm.prank(USER);
        harness.transferFrom(address(this), USER, AMOUNT);
        assertEq(
            harness.balanceOf(address(this)),
            harness.totalSupply() - AMOUNT
        );
        assertEq(harness.balanceOf(USER), AMOUNT);
        assertEq(harness.allowance(address(this), USER), 0);
    }
    function testTransferFromMoreThanAllowanceReverts() public {
        harness.approve(USER, AMOUNT - 10);
        vm.expectRevert();
        vm.prank(USER);
        harness.transferFrom(address(this), USER, AMOUNT);
    }
    function testTransferAndCallToEoaMovesBalance() public {
        bool success = harness.transferAndCall(USER, AMOUNT, "");
        assertTrue(success);
        assertEq(harness.balanceOf(USER), AMOUNT);
        assertEq(
            harness.balanceOf(address(this)),
            harness.totalSupply() - AMOUNT
        );
    }
}
