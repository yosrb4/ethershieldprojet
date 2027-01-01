// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {SecureWallet} from "../../src/03-tx-origin/SecureWallet.sol";
import {AttackerSecure} from "../../src/03-tx-origin/AttackerSecure.sol";

contract TxOriginSecureTest is Test {
    SecureWallet public wallet;
    AttackerSecure public attacker;

    address public owner = makeAddr("owner");
    address public hacker = makeAddr("hacker");

    function setUp() public {
        vm.deal(owner, 10 ether);
        vm.prank(owner, owner);
        wallet = new SecureWallet{value: 10 ether}();

        vm.prank(hacker);
        attacker = new AttackerSecure(address(wallet));
    }

    /// @notice L'attaque doit maintenant echouer
    function test_ExploitFailsOnSecureWallet() public {
        assertEq(wallet.totalBalance(), 10 ether);

        vm.prank(owner, owner);
        vm.expectRevert("Pas le proprietaire");
        attacker.claimReward();

        // Le wallet garde ses fonds
        assertEq(wallet.totalBalance(), 10 ether);
    }

    /// @notice Le owner peut toujours retirer normalement
    function test_HonestTransferStillWorks() public {
        vm.prank(owner, owner);
        wallet.transfer(payable(owner));

        assertEq(wallet.totalBalance(), 0);
        assertEq(owner.balance, 10 ether);
    }
}
