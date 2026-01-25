//
//  Item.swift
//  Xinsi
//
//  Created by Jeremy Shi on 2026/1/24.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
