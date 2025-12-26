// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {ERC1967Proxy} from "lib/openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract DecenSCProxy is ERC1967Proxy {
    constructor(
        address implementation,
        bytes memory data
        // bytes memory data contains the encoded call to initialize()

    ) ERC1967Proxy(implementation, data) {}
}
