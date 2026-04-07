// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test, console} from "forge-std/Test.sol";
import {TodoUpgradeable} from "../src/TodoUpgradeable.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract TodoUpgradeableTest is Test {
    TodoUpgradeable public todo;

    function setUp() public {
        // 1. Deploy the "Logic" Implementation Contract
        TodoUpgradeable implementation = new TodoUpgradeable();

        // 2. Encode the initialize() function call
        bytes memory initData = abi.encodeWithSelector(TodoUpgradeable.initialize.selector);

        // 3. Deploy the Proxy, pointing it to the logic contract, and passing the init data
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);

        // 4. Cast the Proxy address to the TodoUpgradeable type so we can call functions on it
        todo = TodoUpgradeable(address(proxy));
    }

    function test_InitializeSetsState() public {
        // Test that the proxy is properly initialized
        assertEq(todo.todoCounter(), 0);
    }

    function test_CreateTodo() public {
        // Interact with the proxy just like a normal contract!
        todo.createTodo("Buy groceries", block.timestamp + 1 days);
        
        assertEq(todo.todoCounter(), 1);
        
        // Fetch the struct
        (uint id, address owner, string memory text, TodoUpgradeable.Status status, uint deadline) = todo.todos(1);
        
        assertEq(owner, address(this));
        assertEq(text, "Buy groceries");
    }
}