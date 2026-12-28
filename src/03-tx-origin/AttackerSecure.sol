// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {SecureWallet} from "./SecureWallet.sol";

contract AttackerSecure {
    SecureWallet public immutable wallet;
    address public immutable hacker;

    constructor(address _wallet) {
        wallet = SecureWallet(payable(_wallet));
        hacker = msg.sender;
    }

    function claimReward() external {
        wallet.transfer(payable(address(this)));
    }

    receive() external payable {}
}
