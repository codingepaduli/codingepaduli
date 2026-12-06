---
type: "java"
title: "Esercizi in Java su OOP"
description: "Esercizi in Java su OOP"
date: 2020-04-20
publishdate: 2020-04-20
lastmod: 2020-04-20
categories: ["coding", "tools", "java"]
keywords: ["coding", "tools", "java"]
draft: true
toc: false
summary: "Esercizi in Java su OOP"
---

# Esercizi in Java su OOP

## Esercizio 1

Creare un progetto Java, basato su Gradle o Maven, contenente la classe Java assegnata di seguito con il relativo costruttore ed il relativo metodo di stampa delle proprietà:

- classe "Cavallo" con le proprietà nome, età e ID;
- classe "Cammello" con le proprietà nome, tempo massimo senz'acqua e paese d'origine;
- classe "Cane" con le proprietà nome, razza e numero libretto;
- classe "Giraffa" con le proprietà nome, altezza e peso;
- classe "Struzzo" con le proprietà nome, zoo di appartenenza e numero "pulcini";
- classe "Leopardo" con le proprietà nome, velocità raggiungibile e numero cuccioli;
- classe "Tirannosauro" con le proprietà nome, era preistorica in cui è vissuto e nome del paese in cui è stato trovato il fossile;
- classe "Branzino" con le proprietà nome, lunghezza e numero uova prodotte;
- classe "Orso" con le proprietà nome, inizio letargo e fine letargo;
- classe "Rondine" con le proprietà nome, kilometri percorsi e nome dello stato in cui migra;
- classe "Ippopotamo" con le proprietà nome, peso e percentuale di umidità dell'ambiente in cui vive;

Una volta creata la classe, realizzare un metodo eseguibile "main" nel quale creare l'istanza della classe e ne stampa le proprietà. Il progetto deve essere corredato di documentazione (JavaDoc).

## Esercizi Multi-Threads

Realizzare un programma che riempe un vettore di 1.000.000 elementi con numeri casuali.
Deve eseguire quindi 4 thread per la somma in parallelo degli elementi del vettore.
Un semaforo attende il completamento delle operazioni dei threads, poi somma i 4 risultati.

<!-- markdownlint-disable MD044 -->

Soluzione:

- [SommaMultithread.java](/static/coding/java/SommaMultithread.java);
- [SommaMultithread.java](/static/coding/java/SommaThread.java);
