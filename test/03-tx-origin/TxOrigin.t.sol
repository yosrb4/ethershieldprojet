// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {VulnerableWallet} from "../../src/03-tx-origin/VulnerableWallet.sol";
import {Attacker} from "../../src/03-tx-origin/Attacker.sol";

contract TxOriginTest is Test {
    VulnerableWallet public wallet;
    Attacker public attacker;

    address public owner = makeAddr("owner");
    address public hacker = makeAddr("hacker");

    function setUp() public {
        // Le owner deploie son wallet avec 10 ETH dedans
        vm.deal(owner, 10 ether);
        vm.prank(owner, owner);
        wallet = new VulnerableWallet{value: 10 ether}();

        assertEq(wallet.totalBalance(), 10 ether);
        assertEq(wallet.owner(), owner);

        // Le hacker deploie son contrat piege, cible le wallet de l'owner
        vm.prank(hacker);
        attacker = new Attacker(address(wallet));
    }

    /// @notice Prouve que la victime (owner), en appelant le piege,
    ///         se fait voler son wallet sans s'en rendre compte
    function test_ExploitStealsWallet() public {
        assertEq(wallet.totalBalance(), 10 ether);

        // L'owner clique sur le "piege" (ex: faux site, bouton cadeau)
        // sans savoir que ca va declencher le vol
        vm.prank(owner, owner);
        attacker.claimReward();

        // Le wallet est vide : les fonds sont partis chez l'attaquant
        assertEq(wallet.totalBalance(), 0);
        assertEq(address(attacker).balance, 10 ether);
    }
}
