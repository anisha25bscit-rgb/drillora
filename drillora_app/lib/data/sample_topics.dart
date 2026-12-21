import '../models/drill_topic.dart';

const List<DrillTopic> sampleTopics = <DrillTopic>[
  DrillTopic(
    id: 'earthquake',
    title: 'Earthquake',
    phase: 'During',
    category: 'Natural Hazard',
    summary:
        'Protect yourself from falling debris while the ground is shaking and check for hazards once it stops.',
    explanation:
        'Strong shaking can last only seconds but cause ceilings, shelves and glass to fail. Drop low, cover your head and neck under a sturdy table, and hold on until motion stops. Do not run outside or use lifts during shaking. When it is safe, check yourself and others, put on shoes, and leave damaged buildings using the stairs.',
    examples: <String>[
      'Drop, Cover and Hold On under a sturdy table.',
      'Move away from windows, cabinets and hanging objects and crouch against an interior wall.',
      'Stay in place until shaking stops, then evacuate by the stairs.',
    ],
    checklistSteps: <String>[
      'Drop to the floor and cover your head and neck.',
      'Hold on to a sturdy table until the shaking stops.',
      'Keep clear of windows, cabinets and hanging objects.',
      'Avoid lifts and stairwells with visible damage.',
      'Check for injuries and report hazards after leaving the building.',
    ],
    keyPoints: <String>[
      'Drop, Cover, Hold On is the default response.',
      'Do not use lifts during or immediately after shaking.',
      'Wear sturdy shoes before moving through debris.',
      'Expect aftershocks and re-assess before re-entering.',
    ],
  ),
  DrillTopic(
    id: 'fire',
    title: 'Fire',
    phase: 'Before',
    category: 'Fire Safety',
    summary:
        'Prepare escape routes and alarm systems before a fire starts so everyone can leave quickly.',
    explanation:
        'Fires spread quickly through smoke and heat, and smoke inhalation is the main danger. Know two ways out of every room, keep exits clear, test alarms monthly, and store extinguishers where they can be reached. Agree on an outdoor meeting point and practise until the response is automatic.',
    examples: <String>[
      'Test smoke alarms monthly and replace batteries as needed.',
      'Keep a fire extinguisher in the kitchen, away from the stove.',
      'Practise crawling low under smoke to the nearest exit.',
    ],
    checklistSteps: <String>[
      'Identify two exits from every room and keep them unobstructed.',
      'Test smoke alarms and confirm audible coverage on every floor.',
      'Check extinguisher pressure gauges and expiry dates.',
      'Store flammable materials away from heat sources.',
      'Agree on an outdoor meeting point and share it with everyone.',
    ],
    keyPoints: <String>[
      'Never use a lift during a fire.',
      'Crawl low beneath smoke and close doors behind you.',
      'Only fight a small fire if trained and you have a clear exit.',
      'Get out first, then call emergency services from a safe place.',
    ],
  ),
  DrillTopic(
    id: 'flood',
    title: 'Flood',
    phase: 'After',
    category: 'Natural Hazard',
    summary:
        'Return safely after floodwater recedes, avoiding contaminated water and damaged structures.',
    explanation:
        'Floodwater hides holes, strong currents and electrical hazards, and it is often contaminated. Wait for an official all-clear before returning. Photograph damage for insurance, discard food that touched floodwater, and dry the building gradually to limit mould. Do not re-enter a building that smells of gas or shows structural cracks.',
    examples: <String>[
      'Wait for the all-clear before driving back into a flooded area.',
      'Discard mattresses and food that contacted floodwater.',
      'Photograph damage before starting cleanup.',
    ],
    checklistSteps: <String>[
      'Confirm the area is safe and official access is allowed.',
      'Wear boots, gloves and a mask during cleanup.',
      'Turn off electricity and gas before inspecting water damage.',
      'Remove wet materials and ventilate to prevent mould.',
      'Document damage and contact your insurer.',
    ],
    keyPoints: <String>[
      'Never drive or walk through floodwater.',
      'Avoid contact with floodwater; it may be contaminated.',
      'Do not re-enter a structurally damaged building.',
      'Move to higher ground if water begins to rise again.',
    ],
  ),
  DrillTopic(
    id: 'cyclone',
    title: 'Cyclone',
    phase: 'Before',
    category: 'Weather Hazard',
    summary:
        'Secure the site and stock essential supplies before high winds and heavy rain arrive.',
    explanation:
        'Cyclones bring destructive wind, flying debris and storm surge. Track official warnings, bring loose objects indoors, board or tape windows, and charge devices. Identify an interior room on the lowest floor away from windows, and prepare a go-bag in case evacuation is ordered. Stay away from coastal and low-lying areas.',
    examples: <String>[
      'Bring outdoor furniture and signage indoors.',
      'Charge phones and pack a torch, radio and first-aid kit.',
      'Choose an interior bathroom or hallway as a shelter room.',
    ],
    checklistSteps: <String>[
      'Monitor official forecasts and note the expected arrival time.',
      'Secure or remove loose outdoor objects.',
      'Board windows or fit shutters on exposed sides.',
      'Fill clean water containers and charge essential devices.',
      'Confirm the shelter room and evacuation route with your team.',
    ],
    keyPoints: <String>[
      'Stay away from windows during the worst winds.',
      'Follow evacuation orders immediately; do not wait for visual confirmation.',
      'Keep a battery radio for updates if power fails.',
      'Avoid coastal and low-lying areas during storm surge.',
    ],
  ),
  DrillTopic(
    id: 'medical-emergency',
    title: 'Medical Emergency',
    phase: 'During',
    category: 'Health',
    summary:
        'Stabilise the situation and get professional help quickly without putting yourself at risk.',
    explanation:
        'Check the scene before approaching: traffic, fire, electricity and hazardous materials can injure rescuers too. Call emergency services with an exact location, then provide basic care within your training. Control bleeding with direct pressure, keep the person still, and do not move them unless the scene is unsafe. Send someone to guide responders in.',
    examples: <String>[
      'Apply firm direct pressure to a bleeding wound with a clean cloth.',
      'Call emergency services and give the exact floor and room.',
      'Begin CPR if the person is unresponsive and you are trained.',
    ],
    checklistSteps: <String>[
      'Check the scene for danger before approaching the person.',
      'Call emergency services and share the precise location.',
      'Check responsiveness and breathing, and send someone for help.',
      'Control bleeding with direct pressure using a clean cloth.',
      'Keep the person warm and still until responders take over.',
    ],
    keyPoints: <String>[
      'Do not move an injured person unless the scene is unsafe.',
      'Give only care you are trained to provide.',
      'Stay with the person and hand over clearly to responders.',
      'Send someone to guide emergency services to the location.',
    ],
  ),
  DrillTopic(
    id: 'evacuation-drill',
    title: 'Evacuation Drill',
    phase: 'During',
    category: 'Preparedness',
    summary:
        'Practise leaving the building calmly and account for everyone at the assembly point.',
    explanation:
        'A timed evacuation drill tests whether routes, alarm cues and wardens work under pressure. Walk briskly, keep aisles clear, and help visitors without running. Do not use lifts or stop to collect belongings. At the assembly area, wardens take a headcount and report missing people to the coordinator before the all-clear.',
    examples: <String>[
      'Follow the nearest marked exit when the alarm sounds.',
      'Assist a visitor to the assembly point without using a lift.',
      'Report a missing colleague to the floor warden.',
    ],
    checklistSteps: <String>[
      'Move to the nearest marked exit without running.',
      'Leave belongings behind and keep stairways clear.',
      'Follow wardens and assist anyone who needs help.',
      'Gather at the assigned assembly point.',
      'Confirm the headcount and report missing people.',
    ],
    keyPoints: <String>[
      'Never use lifts during an evacuation.',
      'Account for everyone at the assembly point.',
      'Wait for the official all-clear before re-entering.',
      'Walk briskly; do not run or push.',
    ],
  ),
];
