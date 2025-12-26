// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "lib/forge-std/src/Script.sol";
import {DecenSCImplementationV2} from "../src/DecenSCImplementation2.sol";
import {ERC1967Proxy} from "lib/openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployProxyDecenSC is Script {

    address[] public tokenAddresses;
    address[] public priceFeedAddresses;


    function run() public returns (address, address) {

        HelperConfig helperConfig = new HelperConfig();
        (address wethUsdPriceFeed, address weth, uint256 deployerKey) = helperConfig.getActiveNetworkConfig();
        
        vm.startBroadcast(deployerKey);
        
        // 1. Deploy implementation contract
        DecenSCImplementationV2 implementation = new DecenSCImplementationV2();

        // 2. Prepare initialization data
        bytes memory initData = abi.encodeWithSelector(
            DecenSCImplementationV2.initialize.selector,
            "DecenSC",
            "DSC", 
            msg.sender,
            helperConfig.getTokenAddresses(),      // Get from HelperConfig
            helperConfig.getPriceFeedAddresses()   // Get from HelperConfig
        );
        
        // 3. Deploy proxy with implementation and initialization data
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);
        
        vm.stopBroadcast();
        
        return (address(proxy), address(implementation));
    }
}
