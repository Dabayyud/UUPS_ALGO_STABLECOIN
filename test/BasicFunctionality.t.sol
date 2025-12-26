// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "lib/forge-std/src/Test.sol";
import {DecenSCImplementationV2} from "../src/DecenSCImplementation2.sol";
import {ERC1967Proxy} from "lib/openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {HelperConfig} from "../script/HelperConfig.s.sol";
import {Vm} from "lib/forge-std/src/Vm.sol";
import {DecenSCImplementationV2} from "../src/DecenSCImplementation2.sol";
import {MockERC20} from "../test/MockERC20.t.sol";


contract BasicFunctionalityTest is Test {
    DecenSCImplementationV2 decenSC;
    address public proxyAddress;
    address public owner;
    address public newOwner;
    address implementationAddress;
    address public mockERC20Address;
    MockERC20 public mockERC20;
    HelperConfig helperConfig;
    address wETHAddress;
    address wethUsdPriceFeed;
    uint256 deployerKey;
    address[] tokenAddresses;
    address[] priceFeedAddresses;
    uint256 public constant ETH_INITIAL_SUPPLY = 1000 * 1e18; // 1000 wETH for testing

    function setUp() public {
        helperConfig = new HelperConfig(); // Initialize HelperConfig to access its functions
        (wethUsdPriceFeed, wETHAddress, deployerKey) = helperConfig.getActiveNetworkConfig(); // Get active network config
        tokenAddresses = helperConfig.getTokenAddresses();
        priceFeedAddresses = helperConfig.getPriceFeedAddresses();
        vm.startBroadcast(deployerKey);
        DecenSCImplementationV2 implementation = new DecenSCImplementationV2();

        bytes memory initData = abi.encodeWithSelector(
            DecenSCImplementationV2.initialize.selector,
            "DecenSC",
            "DSC", 
            msg.sender,
            tokenAddresses,
            priceFeedAddresses
        );

        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData); // Deploy proxy
        proxyAddress = address(proxy);
        implementationAddress = address(implementation);
        decenSC = DecenSCImplementationV2(proxyAddress);
        owner = msg.sender;
        newOwner = vm.addr(1);

        mockERC20 = new MockERC20("MockERC20", "MERC20", 6767e18);
        mockERC20Address = address(mockERC20);

        vm.stopBroadcast();
    }

    function testInitialization() public {
        assertEq(decenSC.name(), "DecenSC");
        assertEq(decenSC.symbol(), "DSC");
        assertEq(decenSC.owner(), msg.sender);
    }

    function testProxyPointsToImplementation() public {
        bytes32 IMPLEMENTATION_SLOT = 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;
        address storedImplementation = address(uint160(uint256(vm.load(proxyAddress, IMPLEMENTATION_SLOT))));
        //^ vm.load reads storage slot directly from blockchain
        assertEq(storedImplementation, implementationAddress);
    }

    function testInitializerIsDisabled() public {
    
        vm.expectRevert(); 
        //^ the NEXT external call should revert
        // solidity evaluates the parameters BEFORE calling the function
        // if the parameters call external functions, those are called first
        decenSC.initialize(
            "DecenSC",
            "DSC", 
            msg.sender,
            tokenAddresses, // Had to change to state variables so that there arent unexpected reverts.
            priceFeedAddresses // same here  
        );
    }

    function testBasicUpgrade() public {
        DecenSCImplementationV2 newImplementation = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementation);
        
        bytes32 IMPLEMENTATION_SLOT = 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;
        
        vm.prank(decenSC.owner());
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");
        
        address storedImplementation = address(uint160(uint256(vm.load(proxyAddress, IMPLEMENTATION_SLOT))));
        assertEq(storedImplementation, newImplementationAddress);
    }

    function testProxyAddressRemainsSameAfterUpgrade() public {
        DecenSCImplementationV2 newImplementation = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementation);

        vm.prank(decenSC.owner());
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");
        assertEq(proxyAddress, address(decenSC));

    }

    function testUpgradeFailsForNonOwner() public {
        DecenSCImplementationV2 newImplementaion = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementaion);

        vm.prank(address(0x12345678));
        vm.expectRevert();
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");
    }

    function testUpgradeWorksAfterOwnershipTransfer() public {
        DecenSCImplementationV2 newImplementaion = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementaion);

        vm.prank(decenSC.owner());
        decenSC.transferOwnership(newOwner);

        vm.prank(newOwner);
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");
    }

    function testUpgradeFailsAfterOwnershipTransferToNonCaller() public {
        DecenSCImplementationV2 newImplementaion = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementaion);

        vm.prank(decenSC.owner());
        decenSC.transferOwnership(newOwner);

        vm.expectRevert();
        vm.prank(owner);
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");
    }

    function testUpgradeToInvalidAddressReverts() public {
        vm.expectRevert();
        vm.prank(owner);
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(address(0), "");
    }

    function testUpgradeToNonUUPSContract() public {
        address newImplementationAddress = mockERC20Address;
        vm.expectRevert();
        vm.prank(owner);
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");
    }

    function testToSameImplementationContract() public {
        address newImplementationAddress = implementationAddress;
        vm.prank(owner);
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");
    }

    // function testUpgradeWithCallData() public {
    // DecenSCImplementationV2 newImplementation = new DecenSCImplementationV2();
    // address newImplementationAddress = address(newImplementation);

    // bytes memory callData = abi.encodeWithSelector(
    //     DecenSCImplementationV2.setNewFeature.selector,
    //     42
    // );

    // vm.prank(owner);
    // // Just test that upgrade + call works without reverting
    // DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, callData);
    
    // bytes32 IMPLEMENTATION_SLOT = 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;
    // address storedImplementation = address(uint160(uint256(vm.load(proxyAddress, IMPLEMENTATION_SLOT))));
    // assertEq(storedImplementation, newImplementationAddress);
    // DecenSCImplementationV2(proxyAddress).setNewFeature(42);
    // }

    function testIfBalancesPersistAfterUpgrade() public {
        DecenSCImplementationV2 newImplementation = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementation);

        // Minting token before upgrade
        uint256 mintAmount = 1000e18;
        vm.prank(owner);
        decenSC.mint(owner, mintAmount);
        uint256 balanceBeforeUpgrade = decenSC.balanceOf(owner);
        assertEq(balanceBeforeUpgrade, mintAmount);

        vm.prank(owner);
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");
        
        uint256 balanceAfterUpgrade = decenSC.balanceOf(owner);
        assertEq(balanceAfterUpgrade, mintAmount);     
    }

    function testCollateralMappingPreservedAfterUpgrade() public {
        DecenSCImplementationV2 newImplementation = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementation);


        // Use deal() to give owner some wETH tokens
        uint256 collateralAmount = 500e18;
        deal(wETHAddress, owner, collateralAmount);

        // Approve the stablecoin contract to spend the tokens
        vm.prank(owner);
        MockERC20(wETHAddress).approve(address(decenSC), collateralAmount);
        
        // Now deposit collateral using the allowed token
        vm.prank(owner);
        decenSC.depositCollateral(wETHAddress, collateralAmount);
        
        uint256 collateralBeforeUpgrade = decenSC.getCollateralDeposited(owner, wETHAddress);
        assertEq(collateralBeforeUpgrade, collateralAmount);

        vm.prank(owner);
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");

        uint256 collateralAfterUpgrade = decenSC.getCollateralDeposited(owner, wETHAddress);
        assertEq(collateralAfterUpgrade, collateralAmount);
    }

    function testMsgSenderCorrectThroughProxy() public {
        DecenSCImplementationV2 newImplementation = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementation);

        vm.prank(owner);
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");

        assertEq(msg.sender, owner);
    }

    function testAddressThisReturnsProxy() public {
        DecenSCImplementationV2 newImplementation = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementation);

        vm.prank(owner);
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");

        assertEq(address(decenSC), proxyAddress);

    }

    function testBlockNumberPersistsAfterUpgrade() public {
        DecenSCImplementationV2 newImplementation = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementation);

        uint256 blockBeforeUpgrade = block.number;

        vm.prank(owner);
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");

        uint256 blockAfterUpgrade = block.number;

        assertEq(blockAfterUpgrade, blockBeforeUpgrade); // upgrade should not change block number, have to mine a new block to see change
    }

    function testImplementationHasDifferentStorage() public {
        DecenSCImplementationV2 newImplementation = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementation);


        bytes32 x = vm.load(proxyAddress, bytes32(uint256(0))); 
        bytes32 y = vm.load(newImplementationAddress, bytes32(uint256(0)));

        assertEq(x, y);
    }

    function testEachStorageSlotIsDifferentAsImplementationStorage() public {
        DecenSCImplementationV2 newImplementation = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementation);

        uint256 slotsToCheck = 25;
        uint256 differentSlots = 0;

        for (uint256 i = 0; i < slotsToCheck; i++) {
            bytes32 proxySlot = vm.load(proxyAddress, bytes32(i));
            bytes32 implementationSlot = vm.load(newImplementationAddress, bytes32(i));
            
            if (proxySlot != implementationSlot) {
                differentSlots++;
            }
        }

        assertTrue(differentSlots > 0, ""); // because implementation has not been initialized, some slots may coincidentally match
    }

    function testProxyCodeSizeIsNonZero() public {
        uint256 codeSize = address(decenSC).code.length;
        assertTrue(codeSize > 0);
    }

    function testProxyCodeSizeRemainsSameAfterUpgrade() public {
        uint256 codeSizeBefore = address(decenSC).code.length;

        DecenSCImplementationV2 newImplementation = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementation);

        vm.prank(owner);
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");

        uint256 codeSizeAfter = address(decenSC).code.length;

        assertEq(codeSizeBefore, codeSizeAfter);
    }

    function testAdminSlotIsUntouchedAfterUpgrade() public {
        bytes32 ADMIN_SLOT = 0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103;
        address adminBefore = address(uint160(uint256(vm.load(proxyAddress, ADMIN_SLOT))));

        DecenSCImplementationV2 newImplementation = new DecenSCImplementationV2();
        address newImplementationAddress = address(newImplementation);

        vm.prank(owner);
        DecenSCImplementationV2(proxyAddress).upgradeToAndCall(newImplementationAddress, "");

        address adminAfter = address(uint160(uint256(vm.load(proxyAddress, ADMIN_SLOT))));

        assertEq(adminBefore, adminAfter);
    }

    
}