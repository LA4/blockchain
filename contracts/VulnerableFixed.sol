// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * VulnerableFixed.sol - Séance 5, TD Hardhat
 *
 * Version CORRIGÉE de Vulnerable.sol : on applique le pattern
 * checks-effects-interactions dans le bon ordre.
 *
 * LA CORRECTION : le solde est décrémenté (effect) AVANT l'envoi de l'ETH
 * (interaction). Ainsi, si l'attaquant essaie de rappeler withdraw() depuis
 * son receive(), le solde est déjà à 0 et le require() bloque l'appel.
 *
 * Pour le TD : renommez ce fichier en Vulnerable.sol (ou copiez son contenu
 * par-dessus) après avoir observé l'attaque réussie, puis relancez le test
 * d'attaque pour constater qu'il échoue désormais.
 */
contract VulnerableFixed {
    mapping(address => uint256) public balances;

    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    // FONCTION CORRIGÉE : ordre CHECKS -> EFFECTS -> INTERACTIONS (correct)
    function withdraw(uint256 amount) public {
        require(balances[msg.sender] >= amount, "Solde insuffisant");             // CHECK

        balances[msg.sender] -= amount;                                            // EFFECT (avant l'envoi !)

        (bool success, ) = msg.sender.call{value: amount}("");                     // INTERACTION (en dernier)
        require(success, "Echec de l'envoi");
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
