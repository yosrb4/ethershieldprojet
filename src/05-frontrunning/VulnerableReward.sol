// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title VulnerableReward
/// @notice LABORATOIRE EtherShield : contrat VOLONTAIREMENT vulnérable (Front-running).
///         À ne jamais déployer sur un réseau public.
contract VulnerableReward {
    bytes32 public immutable solutionHash;
    address public winner;

    event Solved(address indexed winner, uint256 amount);

    constructor(bytes32 _solutionHash) payable {
        solutionHash = _solutionHash;
    }

    /// @notice Le premier qui envoie la bonne solution gagne la récompense.
    function solve(string calldata solution) external {
        // FAILLE (Front-running) : la solution circule en clair dans le mempool.
        // Un attaquant peut la copier et payer plus de gas pour passer en premier.
        require(winner == address(0), "Deja resolu");
        require(keccak256(bytes(solution)) == solutionHash, "Mauvaise solution");

        winner = msg.sender;
        uint256 reward = address(this).balance;
        emit Solved(msg.sender, reward);

        (bool ok,) = msg.sender.call{value: reward}("");
        require(ok, "Transfert echoue");
    }
}