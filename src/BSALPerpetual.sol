//SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract BsalPerpetual {
    IERC20 public immutable usdt;

    mapping(address => uint256) public lpBalances; // Total amount in the pool
    mapping(address => uint256) public TraderCollateral; // Total amoung trader has
    mapping(address => uint256) private traderPositionSize; //Total leverage user got

    uint256 public totalLiquidity;
    uint256 public reservedLiquidity;

    uint256 public constant MIN_DEPOSIT = 10e6; // 10 USDT

    constructor(address _usdt) {
        usdt = IERC20(_usdt);
    }

    function deposit(uint256 amount) public {
        if (amount < MIN_DEPOSIT) {
            revert("Deposit atleast $10 !");
        }

        bool success = usdt.transferFrom(msg.sender, address(this), amount);

        if (!success) {
            revert("USDT transfer failed!");
        }

        lpBalances[msg.sender] += amount;
        totalLiquidity += amount;
    }

    function withdraw(uint256 amount) public {
        if (amount > lpBalances[msg.sender]) {
            revert("Insufficient balance to withdraw!");
        }

        if (totalLiquidity - amount <= reservedLiquidity) {
            revert("Some amount you want to withdraw is already in use!");
        }

        lpBalances[msg.sender] -= amount;
        totalLiquidity -= amount;

        bool success = usdt.transfer(msg.sender, amount);
        if (!success) {
            revert("Withdraw Failed!");
        }
    }

    function depositCollateral(uint256 amount) public {
        require(amount > 1e6,"Minimum deposit should be $1");

        bool success = usdt.transferFrom(msg.sender, address(this), amount);

        if (!success) {
            revert("USDT transfer failed!");
        }

        TraderCollateral[msg.sender] += amount;       
    }

    function askLeverage(uint256 leverage) public {
        if (traderPositionSize[msg.sender] != 0) {
            revert("You already have a Trade Leverage booked");
        }

        if (TraderCollateral[msg.sender] < 1e6) {
            revert(
                "Please Deposit more than $1 Collateral First To Get Leverage"
            );
        }

        if (leverage < 2 || leverage > 5) {
            revert(
                "You are supposed to ask atleast more than 2x and less than 5x for leverage!"
            );
        }

        uint256 LeverageToBeAdded = TraderCollateral[msg.sender] * leverage;

        require(
            reservedLiquidity + LeverageToBeAdded <= TotalLiquidityToTrade(),
            "Sorry, No funds available to Trade!"
        );

        traderPositionSize[msg.sender] += LeverageToBeAdded;
        reservedLiquidity += LeverageToBeAdded;
    }

    function liquidateUser() public {}

    function TotalLiquidityToTrade() private view returns (uint256) {
        return (totalLiquidity * 70) / 100;
    }

    function maxToleratableLoss() private {}

    function liquidateState() private {}
}
