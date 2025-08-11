// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/BalanceChecker.sol";

contract BalanceCheckerIntegrationTest is Test {
    BalanceChecker public balanceChecker;
    address user1 = address(0x1);
    address user2 = address(0x2);
    
    function setUp() public {
        balanceChecker = new BalanceChecker();
        
        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);
    }
    
    function testFundsLockedWithMultipleUsers() public {
        // User1 deposits 1 ETH
        vm.prank(user1);
        balanceChecker.deposit{value: 1 ether}();
        
        // User2 deposits 2 ETH
        vm.prank(user2);
        balanceChecker.deposit{value: 2 ether}();
        
        // Contract now has 3 ETH (1 + 2)
        assertEq(address(balanceChecker).balance, 3 ether);
        assertEq(balanceChecker.totalDeposited(), 3 ether);
        
        // Someone sends 0.5 ETH directly to contract
        address(balanceChecker).call{value: 0.5 ether}("");
        
        // Now withdrawals are locked because balance (3.5) != totalDeposited (3)
        vm.prank(user1);
        vm.expectRevert("Balance mismatch");
        balanceChecker.withdraw(0.5 ether);
        
        vm.prank(user2);
        vm.expectRevert("Balance mismatch");
        balanceChecker.withdraw(1 ether);
        
        // Funds are completely locked
        assertEq(address(balanceChecker).balance, 3.5 ether);
        assertEq(balanceChecker.totalDeposited(), 3 ether);
    }
}