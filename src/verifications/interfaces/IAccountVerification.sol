// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface IAccountVerification{

    function isVerified() external view returns(bool);
    function startVerification() external;
    function verify() external returns(bool);

}
