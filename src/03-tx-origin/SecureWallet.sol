// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title SecureWallet
/// @notice Version corrigee de VulnerableWallet : utilise msg.sender
///         au lieu de tx.origin pour verifier le proprietaire.
contract SecureWallet {
    address public owner;

    event Deposit(address indexed from, uint256 amount);
    event Transfer(address indexed to, uint256 amount);

    constructor() payable {
        owner = msg.sender;
    }

    function deposit() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    /// @notice Transferer tout le contenu du wallet, de maniere securisee
    function transfer(address payable destination) external {
        require(msg.sender == owner, "Pas le proprietaire");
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
