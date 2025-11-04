// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract SimpleDecentralizedBank {

    // Track user balances
    mapping(address => uint256) public balances;

    // Event logs for on-chain record
    event Deposit(address indexed user, uint256 amount, uint256 timestamp);
    event Withdrawal(address indexed user, uint256 amount, uint256 timestamp);

    // Deposit ETH into the bank (no inputs)
    function deposit() public payable {
        require(msg.value > 0, "Must send ETH to deposit");
        balances[msg.sender] += msg.value;

        emit Deposit(msg.sender, msg.value, block.timestamp);
    }

    // Withdraw entire balance (no inputs)
    function withdraw() public {
        uint256 amount = balances[msg.sender];
        require(amount > 0, "No funds to withdraw");

        // Set balance to zero before transfer (reentrancy protection)
        balances[msg.sender] = 0;

        // Transfer ETH to user
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer failed");

        emit Withdrawal(msg.sender, amount, block.timestamp);
    }

    // View user's balance (no inputs)
    function checkMyBalance() public view returns (uint256) {
        return balances[msg.sender];
    }

    // Fallback to accept direct ETH transfers
    receive() external payable {
        deposit();
    }
}
