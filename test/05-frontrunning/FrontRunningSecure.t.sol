// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {SecureReward} from "../../src/05-frontrunning/SecureReward.sol";
import {AttackerSecure} from "../../src/05-frontrunning/AttackerSecure.sol";

contract FrontRunningSecureTest is Test {
    SecureReward target;
    AttackerSecure attacker;

    address alice = makeAddr("alice");
    bytes32 salt = keccak256("secret-alice");

    function setUp() public {
        target = new SecureReward{value: 1 ether}(keccak256("ethershield"));
        attacker = new AttackerSecure(address(target));

        // Alice publie seulement son empreinte, puis un bloc passe
        vm.prank(alice);
        target.commit(keccak256(abi.encode(alice, "ethershield", salt)));
        vm.roll(block.number + 1);
    }

    /// Un utilisateur honnête gagne la récompense.
    function test_HonestUserWins() public {
        vm.prank(alice);
        target.reveal("ethershield", salt);

        assertEq(target.winner(), alice);
        assertEq(alice.balance, 1 ether);
    }

    /// Copier la révélation d'Alice ne sert plus à rien.
    function test_AttackerCannotCopyReveal() public {
        vm.expectRevert("Aucun commit");
        attacker.attack("ethershield", salt);

        vm.prank(alice);
        target.reveal("ethershield", salt);
        assertEq(target.winner(), alice);
    }

    /// Un commit tardif ne peut pas être révélé dans le même bloc.
    function test_AttackerCannotRevealInSameBlock() public {
        attacker.lateCommit("ethershield", salt);

        vm.expectRevert("Revelation trop tot");
        attacker.attack("ethershield", salt);
    }

    /// Fuzzing : aucune adresse sans commit ne peut voler la récompense.
    function testFuzz_StrangerCannotSteal(address stranger) public {
        vm.assume(stranger != alice);
        vm.prank(stranger);
        vm.expectRevert("Aucun commit");
        target.reveal("ethershield", salt);
    }
}