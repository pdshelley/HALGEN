//===----------------------------------------------------------------------===//
//
// Package.swift
// CoreAVR
//
// Created by Swift AVR Generator on <DATE>.
// Copyright © <YEAR> Paul Shelley. All rights reserved.
//
//===----------------------------------------------------------------------===//




// swift-tools-version:5.7

import PackageDescription

let package = Package(
    name: "CoreAVR",
    products: [
        .library(
            name: "CoreAVR",
            targets: ["CoreAVR"]
        )
    ],
    targets: [
        .target(
            name: "CoreAVR"
        )
    ]
)
