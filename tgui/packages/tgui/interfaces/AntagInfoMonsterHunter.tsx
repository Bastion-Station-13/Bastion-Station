import type { BooleanLike } from 'common/react';
import { useBackend } from '../backend';
import {
  Box,
  Button,
  Dimmer,
  DmIcon,
  Flex,
  Icon,
  Section,
  Stack,
} from '../components';
import { Window } from '../layouts';
import type { Objective } from './common/Objectives';

type HunterWeapon = {
  id: string;
  name: string;
  desc: string;
  icon: string;
  icon_state: string;
};

type Info = {
  weapon_claimed: BooleanLike;
  claimed_martial_art: BooleanLike;
  rabbits_spotted: number;
  rabbits_remaining: number;
  all_completed: BooleanLike;
  apocalypse: BooleanLike;
  objectives: Objective[];
  weapons: HunterWeapon[];
};

const HunterObjectives = (props) => {
  const {
    act,
    data: { objectives = [], all_completed, rabbits_remaining, apocalypse },
  } = useBackend<Info>();
  return (
    <Section fill title="Objectives">
      <Stack vertical align="center">
        <Stack.Item>
          {objectives.map((objective) => (
            <Box key={objective.explanation}>
              <Stack align="baseline">
                <Stack.Item>
                  <Icon
                    name={objective.complete ? 'check' : 'times'}
                    color={objective.complete ? 'good' : 'bad'}
                    size={2}
                    verticalAlign="middle"
                  />
                </Stack.Item>
                <Stack.Item grow bold>
                  {objective.explanation}
                </Stack.Item>
              </Stack>
            </Box>
          ))}
        </Stack.Item>
        <Stack.Item>
          <Button
            fluid
            textAlign="center"
            align="middle"
            content={'Commence Apocalypse'}
            fontSize="200%"
            disabled={!all_completed || rabbits_remaining > 0 || apocalypse}
            onClick={() => act('reckoning')}
          />
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const HuntersGuide = () => {
  const {
    data: { rabbits_spotted, rabbits_remaining },
  } = useBackend<Info>();
  const total_rabbits = rabbits_remaining + rabbits_spotted;
  return (
    <Section fill title="Hunter's Guide">
      <Stack vertical textAlign="center">
        <Stack.Item>
          Look for the white rabbits! Use their eyes to upgrade your
          hunter&#39;s weapon, the red queen&#39;s card will guide you!
        </Stack.Item>
        <Stack.Item>
          Only once the contract is fullfilled and the rabbits are found will
          you be able to bring upon the{' '}
          <Box inline color="red" bold>
            APOCALYPSE
          </Box>
          !
        </Stack.Item>
        <Stack.Item>
          {rabbits_remaining < 1 ? (
            <Box inline bold textColor="red">
              YOU HAVE FOUND ALL THE WHITE RABBITS.
            </Box>
          ) : (
            <Box inline>
              {'You have found '}
              <Box inline bold textColor="green">
                {rabbits_spotted}
              </Box>
              {' out of '}
              <Box inline bold textColor="red">
                {total_rabbits}
              </Box>
              {' white rabbits.'}
            </Box>
          )}
        </Stack.Item>
      </Stack>
    </Section>
  );
};

/*
const Rabbit = (props: { found?: boolean }) => {
  return (
    <DmIcon
      icon="icons/mob/rabbit.dmi"
      icon_state={props.found ? 'dead_rabbit' : 'white_rabbit'}
      width="64px"
      height="64px"
      mt={'-16px'}
      opacity={props.found ? 0.25 : 1}
    />
  );
};

const Rabbits = () => {
  const {
    data: { rabbits_spotted, rabbits_remaining },
  } = useBackend<Info>();
  return (
    <Section fill title="Rabbits">
      <Rabbit />
      <Rabbit />
      <Rabbit found />
      <Rabbit found />
      <Rabbit found />
    </Section>
  );
};
*/

const HunterWeaponSelection = (props: { weapon: HunterWeapon }) => {
  const {
    act,
    data: { weapon_claimed },
  } = useBackend<Info>();
  const { weapon } = props;
  return (
    <Box className="candystripe" p={1} pb={2}>
      <Flex justify="space-between" align="center">
        <Flex.Item pr={1}>
          <DmIcon
            icon={weapon.icon}
            icon_state={weapon.icon_state}
            verticalAlign="middle"
          />
        </Flex.Item>
        <Flex.Item grow>
          <Flex direction="column">
            <Flex.Item bold>{weapon.name}</Flex.Item>
            <Flex.Item>{weapon.desc}</Flex.Item>
          </Flex>
        </Flex.Item>
        <Flex.Item pl={0.5}>
          <Button
            height="3rem"
            verticalAlignContent="middle"
            bold
            disabled={weapon_claimed}
            onClick={() =>
              act('select', {
                weapon: weapon.id,
              })
            }
          >
            Claim
          </Button>
        </Flex.Item>
      </Flex>
    </Box>
  );
};

<<<<<<< HEAD
=======
const WeaponPicker = () => {
  const {
    data: { weapons = [] },
  } = useBackend<Info>();
  return (
    <Section title="Pick your Hunter tool">
      {weapons.map((weapon) => (
        <HunterWeaponSelection key={weapon.id} weapon={weapon} />
      ))}
    </Section>
  );
};

const HuntersGuide = () => {
  const {
    data: { rabbits_spotted, rabbits_remaining, claimed_martial_art },
  } = useBackend<Info>();
  return (
    <>
      <Section title="Your Duty">
        <Box className="AntagInfoMonsterHunter__yapping">
          <p>
            {claimed_martial_art ? (
              <>
                You are my pawn, and a pawn has exactly one road. You chose no
                blade at all - only your bare hands and <b>Throat Lunge</b> in
                place of a tool. Keep both hands empty when you fight, and do
                try not to make a mess of the carpet.
              </>
            ) : (
              <>
                You are my pawn, and a pawn has exactly one road. First, a
                weapon: claim one at the bottom of the <b>Hunt</b> tab. A trick
                weapon will come up through a rabbit hole, and{' '}
                <b>Mind Your Things</b> fetches it back should you lose it. If
                you take <b>The Ordinary Rabbit</b> instead, you go bare-handed
                and get <b>Throat Lunge</b> in its place.
              </>
            )}
          </p>
          <p>
            There are <b>{rabbits_spotted + rabbits_remaining} rifts</b> under
            my floors. Use the <b>Red Queen card</b> in your hand and it will
            tell you how warm you are, and how many floors up or down. When you
            find one,{' '}
            {claimed_martial_art
              ? 'tear at it with your bare hands'
              : 'strike it with your weapon (or tear at it bare-handed)'}{' '}
            and hold perfectly still until it <b>opens</b>. It takes a while.
            People will watch you do it. Let them.
          </p>
          <p>
            Every rift names one of your prey in the <b>Journal</b>, puts a{' '}
            <b>rabbit eye</b> in your hand, and lets my white rabbits loose on
            the station.
          </p>
          <p>
            When your prey is dead and every rift is open, stand on the station
            and press <b>Commence Apocalypse</b> on the <b>Hunt</b> tab. Then
            you shall be crowned. What happens to everyone else is not your
            concern.
          </p>
        </Box>
      </Section>
      <Section title="Gifts">
        <Box className="AntagInfoMonsterHunter__yapping">
          <p>
            Good pawns are rewarded. Your first rift gives you the{' '}
            <b>Damned Rabbit Mask</b>. Wear it, and you may visit Wonderland
            with <b>To Wonderland</b>, or slip through the walls as a{' '}
            <b>Paradox Rabbit</b>.
          </p>
          <p>
            The second gives you the <b>Hunter&apos;s Revolver</b>, and the
            knack of making <b>bloodsilver bullets</b> out of your own blood.
            The third gives you <b>Follow Suit</b>, which dresses you in a
            proper uniform at last.
          </p>
        </Box>
      </Section>
      <Section title="Your Helpers">
        <Box className="AntagInfoMonsterHunter__yapping">
          <p>
            My white rabbits stop and stare whenever they see your prey. Let
            them stare for a little while, and you will be told where it is. Do
            not kick them. If you would rather not wait, <b>Hunter Vision</b>{' '}
            shows you any prey nearby as a white rabbit, though only for a
            moment.
          </p>
          <p>
            {claimed_martial_art ? (
              <>
                Offer a rabbit eye directly to the empty{' '}
                <b>forge in Wonderland</b> to sharpen your hands. Three eyes,
                three improvements. A fourth would be greedy.
              </>
            ) : (
              <>
                Set your weapon on the <b>forge in Wonderland</b> (or leave it
                empty, if you chose bare hands), then offer the forge a rabbit
                eye. Three eyes, three improvements. A fourth would be greedy.
              </>
            )}
          </p>
        </Box>
      </Section>
      <Section title="Manners for Monsters">
        <Box className="AntagInfoMonsterHunter__yapping">
          <p>
            Only you may fire my revolver. A <b>bloodsilver</b> bullet barely
            scratches, but for a short while your prey cannot heal and cannot
            vanish.
          </p>
          <p>
            Bloodsuckers want a stake. You know how to make <b>hardened</b> and{' '}
            <b>silver stakes</b>. Stake one while it is dead or in torpor, and
            it stays that way.
          </p>
          <p>
            Changelings get up again, which is rude. Bring back a{' '}
            <b>jack in the bomb</b> from Wonderland and set it at their feet.
            Nothing will be left to get up. It goes off a few moments after you
            prime it, so do not dawdle. You cannot prime it in Wonderland, and
            anyone but you who tries will have it go off in their hands.
          </p>
        </Box>
      </Section>
    </>
  );
};

>>>>>>> 053afc52 (The Ordinary Rabbit: monster hunters finally get the martial arts they've been lied to about (also, new rabbit mask sprite) (#13302))
export const AntagInfoMonsterHunter = (props) => {
  const {
    data: { weapons = [], weapon_claimed },
  } = useBackend<Info>();
  return (
    <Window width={650} height={600} theme="spookyconsole">
      <Window.Content scrollable>
        <Stack vertical fill>
          <Stack.Item>
            <HuntersGuide />
          </Stack.Item>
          <Stack.Item>
            <HunterObjectives />
          </Stack.Item>
          <Stack.Item>
            <Section title="Pick your Hunter tool">
              {!!weapon_claimed && (
                <Dimmer fontSize="18px" align="center">
                  <Box bold textColor="red">
                    You have already claimed a weapon.
                  </Box>
                </Dimmer>
              )}
              {weapons.map((weapon) => (
                <HunterWeaponSelection key={weapon.id} weapon={weapon} />
              ))}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
