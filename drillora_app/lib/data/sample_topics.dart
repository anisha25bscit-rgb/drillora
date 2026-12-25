import '../models/drill_topic.dart';

const List<DrillTopic> sampleTopics = [
  DrillTopic(
    id: 'earthquake',
    title: 'Earthquake',
    phase: 'During',
    category: 'Natural Disaster',
    summary:
        'Protect yourself from falling debris while the ground shakes, then evacuate carefully once it stops.',
    explanation:
        'Most earthquake injuries come from falling objects and breaking glass, not collapsing buildings. Drop to your hands and knees, take cover under sturdy furniture, and hold on until the shaking stops. Keep away from windows and heavy shelves, expect aftershocks, and only evacuate once the shaking ends if the building is safe.',
    examples: [
      'Drop under a strong desk while classroom furniture shakes.',
      'Cover your head with a bag or book while crouching indoors.',
      'Move to an open field away from buildings and power lines once outdoors.',
    ],
    checklistSteps: [
      'Drop to your hands and knees before the shaking knocks you down.',
      'Take cover under a sturdy desk or table and protect your head and neck.',
      'Hold on to the furniture until the shaking fully stops.',
      'Stay away from windows, shelves, and elevators; use stairs only after shaking ends.',
      'Move to the open assembly point and wait for the roll call.',
    ],
    keyPoints: [
      'Drop, Cover, and Hold On is the safest response indoors.',
      'Most injuries come from falling objects, not buildings collapsing.',
      'Aftershocks can follow, so stay alert after the first shake.',
      'Evacuate only after the shaking stops and the exit is clear.',
    ],
  ),
  DrillTopic(
    id: 'fire',
    title: 'Fire',
    phase: 'During',
    category: 'Fire Safety',
    summary:
        'Raise the alarm, stay low beneath smoke, and evacuate immediately without collecting belongings.',
    explanation:
        'Smoke and toxic gases spread faster than flames and cause most fire deaths. If you see fire or smoke, raise the alarm at once, leave by the nearest safe staircase, and stay low with a cloth over your nose and mouth. Never use elevators and never go back inside for belongings.',
    examples: [
      'Shout "Fire!" and activate the nearest fire alarm.',
      'Crawl below the smoke layer to reach a stairwell.',
      'Close doors behind you to slow the spread of smoke.',
    ],
    checklistSteps: [
      'Raise the alarm and call the local fire emergency number.',
      'Stay low beneath smoke and cover your nose and mouth.',
      'Leave by the nearest staircase and never use the elevator.',
      'Close doors behind you only if it is safe to do so.',
      'Go to the assembly point and report to the fire marshal.',
    ],
    keyPoints: [
      'Smoke, not flames, is the biggest danger in a fire.',
      'Elevators may fail or open onto a fire floor, so always use stairs.',
      'Never re-enter a burning building until officers declare it safe.',
      'Raising the alarm early gives everyone more time to escape.',
    ],
  ),
  DrillTopic(
    id: 'flood',
    title: 'Flood',
    phase: 'After',
    category: 'Natural Disaster',
    summary:
        'Return only after officials declare it safe, avoid contaminated water, and document damage before cleaning up.',
    explanation:
        'After floodwater recedes, hazards remain: unstable structures, live electrical lines, contaminated water, and hidden debris. Wait for the official all-clear before returning home. Wear boots and gloves, check for gas leaks and damaged wiring, use bottled or boiled water, and photograph the damage for insurance and aid claims.',
    examples: [
      'Wait for officials to declare your area safe before returning home.',
      'Avoid wading in standing water that may hide live wires or sharp debris.',
      'Photograph damaged walls, furniture, and documents before cleaning up.',
    ],
    checklistSteps: [
      'Return home only after authorities declare your area safe.',
      'Check for gas leaks, damaged wiring, and structural cracks before entering.',
      'Wear boots and gloves and keep children and pets away from floodwater.',
      'Drink only bottled or boiled water and discard food touched by floodwater.',
      'Photograph and list all damage before starting cleanup.',
    ],
    keyPoints: [
      'Standing floodwater can hide live electrical wires and sharp debris.',
      'Floodwater is often contaminated and unsafe for drinking or washing.',
      'Do not switch on electricity until a qualified person checks the wiring.',
      'Document damage with photos before cleanup for insurance and aid.',
    ],
  ),
  DrillTopic(
    id: 'cyclone',
    title: 'Cyclone',
    phase: 'Before',
    category: 'Natural Disaster',
    summary:
        'Reinforce your home, stock at least 72 hours of supplies, and follow evacuation orders early.',
    explanation:
        'Cyclones bring destructive winds, storm surge, and flooding that intensify hours before landfall. Prepare early: reinforce doors and windows, clear loose objects, charge devices, and keep emergency supplies for at least 72 hours. If authorities issue an evacuation order, move to a designated shelter before winds make travel dangerous.',
    examples: [
      'Board or tape windows and clear loose roof sheets.',
      'Pack a go-bag with medicines, documents, water, and a flashlight.',
      'Move to a designated cyclone shelter as soon as evacuation is ordered.',
    ],
    checklistSteps: [
      'Track official cyclone warnings and alerts daily.',
      'Reinforce doors and windows and clear loose outdoor objects.',
      'Stock at least 72 hours of food, drinking water, batteries, and medicines.',
      'Charge phones and keep a torch, radio, and first-aid kit ready.',
      'Evacuate early to a designated shelter when officials advise it.',
    ],
    keyPoints: [
      'Cyclone winds can arrive hours before the eye reaches land.',
      'Storm surge and flooding cause most cyclone deaths.',
      'Ignore rumours and follow only official weather and disaster alerts.',
      'The calm eye is temporary; winds resume from the opposite direction.',
    ],
  ),
  DrillTopic(
    id: 'medical_emergency',
    title: 'Medical Emergency',
    phase: 'During',
    category: 'First Aid',
    summary:
        'Call for emergency help early, check the scene and the person, and give first aid until responders arrive.',
    explanation:
        'In any medical emergency, safety comes first: check that the scene is safe, check the person\'s response and breathing, and call emergency services immediately. Do not move a seriously injured person unless they are in immediate danger. Give first aid within your training, keep the person warm, and stay with them until responders take over.',
    examples: [
      'Check response and shout for nearby help.',
      'Press a clean cloth firmly on a bleeding wound.',
      'Start CPR if the person is unresponsive and not breathing normally.',
    ],
    checklistSteps: [
      'Check that the scene is safe before approaching.',
      'Check the person\'s response, breathing, and bleeding.',
      'Call the local emergency number and give a clear location.',
      'Give first aid within your training and keep the person warm.',
      'Stay with the person until emergency responders take over.',
    ],
    keyPoints: [
      'Call emergency services early; every minute matters.',
      'Do not move a seriously injured person unless there is immediate danger.',
      'Start CPR if the person is unresponsive and not breathing normally.',
      'Stay on the line with the dispatcher for guidance.',
    ],
  ),
  DrillTopic(
    id: 'evacuation_drill',
    title: 'Evacuation Drill',
    phase: 'Before',
    category: 'Preparedness',
    summary:
        'Learn your exit routes, know the assembly point, and practise walking out calmly before a real emergency.',
    explanation:
        'Evacuation drills build the habits you need when panic and smoke make thinking hard. Before an emergency, learn every marked exit, know where the assembly point is, and practise leaving quickly without running or collecting belongings. Treat every drill as real so the route becomes automatic when it matters.',
    examples: [
      'Walk the full evacuation route during a scheduled drill.',
      'Show new team members the nearest exit and assembly point.',
      'Time the evacuation and note any bottlenecks along the route.',
    ],
    checklistSteps: [
      'Learn at least two marked exit routes from your building.',
      'Know the location of the designated assembly point.',
      'Leave belongings behind and walk calmly to the nearest exit.',
      'Take part in scheduled drills and time the full evacuation.',
      'Report blocked exits or unclear signage to the safety officer.',
    ],
    keyPoints: [
      'Drills make evacuation routes automatic under stress.',
      'Always walk; running causes trips and panic.',
      'The assembly point must be far enough away to clear the building.',
      'Report hazards found in drills so they are fixed before a real emergency.',
    ],
  ),
];
