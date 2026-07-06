// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * Vulnerable.sol - Séance 5, TD Hardhat
 *
 * Contrat de tirelire volontairement VULNÉRABLE à une attaque par reentrancy,
 * utilisé pour reproduire en local (sans risque) le mécanisme qui a permis
 * le hack de The DAO en 2016.
 *
 * LA FAILLE : dans withdraw(), l'ETH est envoyé (interaction) AVANT que le
 * solde ne soit mis à jour (effect). Cela viole le pattern
 * checks-effects-interactions vu en théorie, et permet à un contrat
 * attaquant de "rappeler" withdraw() pendant l'envoi de l'ETH, avant que
 * son solde ait été décrémenté.
 *
 * NE JAMAIS utiliser ce code en production - il est intentionnellement
 * dangereux, à but pédagogique uniquement.
 */
contract Vulnerable {
    mapping(address => uint256) public balances;

    // Permet de déposer de l'ETH dans le contrat
    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    // FONCTION VULNÉRABLE : ordre CHECKS -> INTERACTIONS -> EFFECTS (incorrect)
    function withdraw(uint256 amount) public {
        require(balances[msg.sender] >= amount, "Solde insuffisant");             // CHECK

        (bool success, ) = msg.sender.call{value: amount}("");                     // INTERACTION (trop tôt !)
        require(success, "Echec de l'envoi");

        balances[msg.sender] -= amount;                                            // EFFECT (trop tard !)
    }

    // Permet de consulter le solde total d'ETH détenu par le contrat
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
