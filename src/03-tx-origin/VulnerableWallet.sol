// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title VulnerableWallet
/// @notice CONTRAT VOLONTAIREMENT VULNERABLE (tx.origin).
///         Usage pedagogique, reseau local uniquement.
contract VulnerableWallet {
    address public owner;

    event Deposit(address indexed from, uint256 amount);
    event Transfer(address indexed to, uint256 amount);

    constructor() payable {
        owner = msg.sender;
    }

    /// @notice Deposer de l'ETH dans le wallet
    function deposit() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    /// @notice Transferer tout le contenu du wallet vers 'destination'
    /// @dev FAILLE : utilise tx.origin au lieu de msg.sender pour verifier le proprietaire
    function transfer(address payable destination) external {
        require(tx.origin == owner, "Pas le proprietaire");
        uint256 amount = address(this).balance;
        destination.transfer(amount);
        emit Transfer(destination, amount);
    }

    function totalBalance() external view returns (uint256) {
        return address(this).balance;
    }

    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }
}
