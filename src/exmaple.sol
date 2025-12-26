//SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {console} from "lib/forge-std/src/console.sol";

contract example {

    uint64 x = type(uint64).max;

    function getNumberOfEvenDigits() public view returns (uint64) {
        uint64 count = 0;
        for (uint64 i = 0; i < x; i++) {
            if (i % 2 == 0) {
                count++;
            }
        }
        return count;
    }
}