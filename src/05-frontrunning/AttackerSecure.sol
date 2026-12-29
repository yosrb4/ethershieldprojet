// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {SecureReward} from "./SecureReward.sol";

/// @title AttackerSecure
/// @notice Contrat malveillant de laboratoire : tente le même front-running
///         contre la version corrigée.
contract AttackerSecure {
    SecureReward public immutable target;

    constructor(address _target) {
        target = SecureReward(_target);
    }

    /// Copie la révélation de la victime.
    function attack(string calldata solution, bytes32 salt) external {
        target.reveal(solution, salt);
    }

    /// Fait son propre commit après avoir vu la solution.
    function lateCommit(string calldata solution, bytes32 salt) external {
        target.commit(keccak256(abi.encode(address(this), solution, salt)));
    }

    receive() external payable {}
}