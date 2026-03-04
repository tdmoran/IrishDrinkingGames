import Foundation

// MARK: - Game Phase

enum GamePhase: Equatable {
    case home
    case playerSetup
    case categorySelection
    case wordReveal
    case clueInput
    case voting
    case results
}

// MARK: - Player

struct Player: Identifiable, Equatable {
    let id = UUID()
    var name: String
    var isImpostor: Bool = false
    var assignedWord: String = ""
    var clue: String = ""
    var votedForId: UUID? = nil
    var score: Int = 0
    var votesReceived: Int = 0
}

// MARK: - Category

struct Category: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let icon: String
    let words: [String]
}

extension Category {
    static let allCategories: [Category] = [
        Category(name: "Animals", icon: "pawprint.fill", words: [
            "Dog", "Cat", "Elephant", "Lion", "Penguin", "Dolphin",
            "Eagle", "Bear", "Rabbit", "Horse", "Shark", "Giraffe",
            "Wolf", "Fox", "Owl", "Monkey", "Whale", "Tiger"
        ]),
        Category(name: "Food & Drink", icon: "fork.knife", words: [
            "Pizza", "Sushi", "Burger", "Taco", "Pasta", "Steak",
            "Ramen", "Curry", "Pancake", "Burrito", "Soup", "Sandwich",
            "Chocolate", "Cheese", "Bacon", "Lobster", "Pretzel", "Waffle"
        ]),
        Category(name: "Countries", icon: "globe.europe.africa.fill", words: [
            "Ireland", "France", "Japan", "Brazil", "Australia", "Canada",
            "Egypt", "Italy", "Mexico", "Germany", "India", "Spain",
            "Norway", "Greece", "Thailand", "Argentina", "Kenya", "Iceland"
        ]),
        Category(name: "Movies", icon: "film.fill", words: [
            "Titanic", "Jaws", "Avatar", "Frozen", "Rocky", "Gladiator",
            "Inception", "Shrek", "Alien", "Grease", "Braveheart", "Up",
            "Joker", "Arrival", "Coco", "Dunkirk", "Her", "Psycho"
        ]),
        Category(name: "Sports", icon: "sportscourt.fill", words: [
            "Soccer", "Basketball", "Tennis", "Golf", "Swimming", "Boxing",
            "Cricket", "Rugby", "Hockey", "Baseball", "Surfing", "Skiing",
            "Wrestling", "Volleyball", "Archery", "Fencing", "Rowing", "Polo"
        ]),
        Category(name: "At the Pub", icon: "mug.fill", words: [
            "Dartboard", "Jukebox", "Pint", "Karaoke", "Cocktail", "Bouncer",
            "Trivia", "Coaster", "Barstool", "Keg", "Whiskey", "Guinness",
            "Snooker", "Ashtray", "Booth", "Tap", "Tipsy", "Cheers"
        ]),
        Category(name: "Music", icon: "music.note", words: [
            "Guitar", "Piano", "Drums", "Violin", "Trumpet", "Flute",
            "Saxophone", "Banjo", "Harp", "Ukulele", "Harmonica", "Cello",
            "Accordion", "Bagpipes", "Tambourine", "Xylophone", "Bongo", "Fiddle"
        ]),
        Category(name: "Occupations", icon: "person.fill", words: [
            "Doctor", "Firefighter", "Teacher", "Chef", "Pilot", "Detective",
            "Astronaut", "Plumber", "Journalist", "Surgeon", "Barista", "Farmer",
            "Lifeguard", "Magician", "Dentist", "Carpenter", "Sailor", "Librarian"
        ])
    ]
}

// MARK: - Drinking Penalty

struct DrinkingPenalty: Identifiable {
    let id = UUID()
    let playerName: String
    let sips: Int
    let reason: String
}
