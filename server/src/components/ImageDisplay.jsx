import React from 'react';
import { Box } from '@adminjs/design-system';

const ImageDisplay = (props) => {
  const { property, record } = props;
  const src = record.params[property.name];

  if (!src) return null;

  return (
    <Box mb="sm">
      <img src={src} style={{ maxHeight: '60px', maxWidth: '100%', objectFit: 'contain', borderRadius: '4px' }} alt="Visual Content" />
    </Box>
  );
};

export default ImageDisplay;
