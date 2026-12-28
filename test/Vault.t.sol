// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {Vault, ILinkToken, Vault__NotLinkToken} from "../src/Vault.sol";

contract VaultTest is Test {
    /*//////////////////////////////////////////////////////////////
                             STATE VARIABLES
    //////////////////////////////////////////////////////////////*/
    ILinkToken internal token;
    Vault internal vault;

    address internal USER = makeAddr("user");
    address internal ATTACKER = makeAddr("attacker");
    uint256 internal constant AMOUNT = 100 ether; // 100 LINK

    /*//////////////////////////////////////////////////////////////
                             FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    function setUp() external {
        token = ILinkToken(deployCode("LinkToken.sol:LinkToken"));
        vault = new Vault(address(token));
        token.transfer(USER, AMOUNT);
    }
    function testTransferAndCallCreditsDeposit() public {
        vm.prank(USER);
        bool success = token.transferAndCall(address(vault), AMOUNT, "");
        assertTrue(success);
        assertEq(vault.deposits(USER), AMOUNT);
        assertEq(token.balanceOf(address(vault)), AMOUNT);
        assertEq(token.balanceOf(USER), 0);
    }
    function testPlainTransferDoesNotCreditDeposit() public {
        vm.prank(USER);
        bool success = token.transfer(address(vault), AMOUNT);
        assertTrue(success);
        assertEq(vault.deposits(USER), 0);
        assertEq(token.balanceOf(USER), 0);
        assertEq(token.balanceOf(address(vault)), AMOUNT);
    }
    function testDirectCallbackForgeryReverts() public {
        vm.prank(ATTACKER);
        vm.expectRevert(
            abi.encodeWithSelector(Vault__NotLinkToken.selector, ATTACKER)
        );
        vault.onTokenTransfer(ATTACKER, AMOUNT, "");
    }
    function testWithdrawReturnsTokens() public {
        vm.startPrank(USER);
        token.transferAndCall(address(vault), AMOUNT, "");
        vault.withdraw(AMOUNT);
        vm.stopPrank();
        assertEq(vault.deposits(USER), 0);
        assertEq(token.balanceOf(USER), AMOUNT);
    }
    function testWithdrawMoreThanDepositReverts() public {
        vm.startPrank(USER);
        token.transferAndCall(address(vault), AMOUNT, "");
        vm.expectRevert();
        vault.withdraw(AMOUNT + 10);
        vm.stopPrank();
        assertEq(vault.deposits(USER), AMOUNT);
        assertEq(token.balanceOf(USER), 0);
    }
}
