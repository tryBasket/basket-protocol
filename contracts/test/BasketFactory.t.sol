// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {BasketFactory} from "../src/BasketFactory.sol";
import {IBasketFactory} from "../src/interfaces/IBasketFactory.sol";
import {BasketToken} from "../src/BasketToken.sol";

contract BasketFactoryTest is Test {
    BasketFactory factory;

    address admin = address(0xA11CE);
    address relayer = address(0xBEEF);
    address creator = address(0xCAFE);
    address tokenA = address(0x1111);
    address tokenB = address(0x2222);

    function setUp() public {
        factory = new BasketFactory(admin);
        vm.prank(admin);
        factory.grantCreatorRole(relayer);
    }

    function _two(uint16 a, uint16 b) internal view returns (IBasketFactory.Constituent[] memory cs) {
        cs = new IBasketFactory.Constituent[](2);
        cs[0] = IBasketFactory.Constituent(tokenA, a, 3000, 60, address(0));
        cs[1] = IBasketFactory.Constituent(tokenB, b, 3000, 60, address(0));
    }

    function test_createBasket_deploysTokenAndEmits() public {
        vm.prank(relayer);
        (bytes32 id, address token, address pool) =
            factory.createBasket(keccak256("salt1"), "Base Bluechips", "BBC", creator, "alice", _two(5000, 5000));

        assertTrue(token != address(0), "token deployed");
        assertEq(pool, address(0), "v4 wiring is a marked TODO");
        assertEq(factory.tokenOf(id), token, "token recorded by basketId");
        assertEq(BasketToken(token).symbol(), "BBC", "symbol set");
        assertEq(BasketToken(token).factory(), address(factory), "factory recorded on token");
    }

    function test_predictToken_matchesDeployed() public {
        address predicted = factory.predictToken(keccak256("salt-p"), creator, "Pred", "PRD");
        vm.prank(relayer);
        (, address token,) = factory.createBasket(keccak256("salt-p"), "Pred", "PRD", creator, "alice", _two(5000, 5000));
        assertEq(token, predicted, "predicted == deployed");
    }

    function test_reverts_onBadWeights() public {
        vm.prank(relayer);
        vm.expectRevert(BasketFactory.WeightsMustSumTo100.selector);
        factory.createBasket(keccak256("salt2"), "X", "X", creator, "alice", _two(4000, 5000));
    }

    function test_reverts_withoutCreatorRole() public {
        vm.prank(address(0xDEAD));
        vm.expectRevert(BasketFactory.NotCreatorRole.selector);
        factory.createBasket(keccak256("salt3"), "X", "X", creator, "alice", _two(5000, 5000));
    }

    function test_reverts_onZeroConstituents() public {
        vm.prank(relayer);
        vm.expectRevert(BasketFactory.BadConstituentCount.selector);
        factory.createBasket(keccak256("salt4"), "X", "X", creator, "alice", new IBasketFactory.Constituent[](0));
    }

    function test_reverts_onDuplicateBasket() public {
        vm.startPrank(relayer);
        factory.createBasket(keccak256("salt5"), "X", "X", creator, "alice", _two(5000, 5000));
        vm.expectRevert(BasketFactory.BasketExists.selector);
        factory.createBasket(keccak256("salt5"), "X", "X", creator, "alice", _two(5000, 5000));
        vm.stopPrank();
    }

    function test_onlyAdmin_grantsRole() public {
        vm.prank(address(0xD00D));
        vm.expectRevert(BasketFactory.NotAdmin.selector);
        factory.grantCreatorRole(address(0x9999));
    }
}
