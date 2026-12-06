// THIS IS A MASSMETA UI FILE
import { type Feature, FeatureSliderInput } from '../base';

export const sound_blooper_volume: Feature<number> = {
  name: 'Blooper volume',
  category: 'SOUND',
  description: 'The volume of the bloops characters speak with.',
  component: FeatureSliderInput,
};

export const sound_blooper_radio_volume: Feature<number> = {
  name: 'Blooper radio volume',
  category: 'SOUND',
  description:
    'The volume of the bloops heard over the radio. This is independent of regular blooper volume.',
  component: FeatureSliderInput,
};

export const sound_blooper_announcement_volume: Feature<number> = {
  name: 'Blooper announcement volume',
  category: 'SOUND',
  description: 'The volume of the bloops reading station announcements.',
  component: FeatureSliderInput,
};
