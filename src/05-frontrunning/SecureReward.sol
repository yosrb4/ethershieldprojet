// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title SecureReward
/// @notice LABORATOIRE EtherShield : version corrigée contre le Front-running
///         avec le schéma commit-reveal.
contract SecureReward {
    struct Commit {
        bytes32 hash;
        uint256 blockNumber;
    }

    bytes32 public immutable solutionHash;
    address public winner;
    mapping(address => Commit) public commits;

    event Committed(address indexed player);
    event Solved(address indexed winner, uint256 amount);

    constructor(bytes32 _solutionHash) payable {
        solutionHash = _solutionHash;
    }

    /// @notice Phase 1 : publier une empreinte liée à son adresse.
    function commit(bytes32 commitment) external {
        require(winner == address(0), "Deja resolu");
        commits[msg.sender] = Commit(commitment, block.number);
        emit Committed(msg.sender);
    }

    /// @notice Phase 2 : révéler la solution, au moins un bloc plus tard.
    function reveal(string calldata solution, bytes32 salt) external {
        require(winner == address(0), "Deja resolu");

        Commit memory c = commits[msg.sender];
        require(c.hash != bytes32(0), "Aucun commit");
        require(block.number > c.blockNumber, "Revelation trop tot");
        require(c.hash == keccak256(abi.encode(msg.sender, solution, salt)), "Commit invalide");
        require(keccak256(bytes(solution)) == solutionHash, "Mauvaise solution");

        winner = msg.sender;
        uint256 reward = address(this).balance;
        emit Solved(msg.sender, reward);

        (bool ok,) = msg.sender.call{value: reward}("");
        require(ok, "Transfert echoue");
    }
}