// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {VulnerableReward} from "../../src/05-frontrunning/VulnerableReward.sol";
import {Attacker} from "../../src/05-frontrunning/Attacker.sol";

contract FrontRunningTest is Test {
    VulnerableReward target;
    Attacker attacker;

    address alice = makeAddr("alice");

    function setUp() public {
        target = new VulnerableReward{value: 1 ether}(keccak256("ethershield"));
        attacker = new Attacker(address(target));
    }

    /// Cas normal : sans attaquant, Alice gagne la récompense.
    function test_NormalSolve_Works() public {
        vm.prank(alice);
        target.solve("ethershield");

        assertEq(target.winner(), alice);
        assertEq(alice.balance, 1 ether);
    }

    /// Exploit : l'attaquant copie la solution d'Alice et passe en premier.
    function test_FrontRunning_StealsReward() public {
        // 1. L'attaquant voit la transaction d'Alice et paie plus de gas
        //    (Forge : on simule l'ordre du bloc en l'appelant en premier)
        vm.txGasPrice(100 gwei);
        attacker.attack("ethershield");

        // 2. La transaction d'Alice arrive ensuite et échoue
        vm.txGasPrice(10 gwei);
        vm.prank(alice);
        vm.expectRevert("Deja resolu");
        target.solve("ethershield");

        // 3. L'attaquant a obtenu la récompense
        assertEq(target.winner(), address(attacker));
        assertEq(address(attacker).balance, 1 ether);
        assertEq(alice.balance, 0);
    }
}