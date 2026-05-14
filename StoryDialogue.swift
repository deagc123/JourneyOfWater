import Foundation

struct StoryDialogue {
    static func lines(for stage: StoryStage) -> [String] {
        switch stage {
        case .title:
            return []

        case .introEarth:
            return [
                "This is Earth, our home.",
                "Water is essential in our daily lives.",
                "We see a lot of water on Earth, but only a small part is safe for humans to drink."
            ]

        case .freshwaterPie:
            return [
                "Without enough fresh water, we cannot survive.",
                "So we treat water that we cannot drink yet until it becomes safe."
            ]

        case .dirtyRiver:
            return [
                "This is where we live.",
                "At first we were clear, but strange substances mixed into us and made us cloudy.",
                "These things make me feel strange... Wait, what is that pipe for? Ahhh—!"
            ]

        case .filterSolids:
            return [
                "Ugh... Where am I?",
                "Why is there a big net over there?",
                "Use the net on the right to sweep away the trash around me.",
                "Hey, it feels much more open now. That’s better."
            ]

        case .carbonMaze:
            return [
                "This activated carbon can help remove tiny pollutants from me.",
                "Brush me with the carbon so tiny particles can stick to its surface.",
                "I look clearer now, but I might still be toxic."
            ]

        case .sedimentation:
            return [
                "This powder is a coagulant. It helps tiny particles stick together.",
                "Drag the powder into the water so it can spread and bind the particles.",
                "Tiny clumps start to form and become heavier.",
                "After some time, they sink to the bottom and the water above looks clearer.",
                "Where am I going next?"
            ]

        case .disinfection:
            return [
            "Tap the valve to add chlorine and try to keep the blue bar inside the green safe zone.",
            "Too little chlorine will not kill germs, and too much will make the water unsafe.",
            "Once the time is over, we will see if the dose is safe."
            ]

        case .homeCup:
            return [
                "From a dirty river drop to a safe glass of water, every step matters."
            ]

        case .ending:
            return [
                "Clean water does not come easily. Let’s protect our rivers and use water wisely every day."
            ]
        }
    }
}

