import React from 'react';
import { Box } from '@adminjs/design-system';

const Base64Display = (props) => {
  const { property, record } = props;
  const src = record.params[property.name];

  if (!src) return null;

  return (
    <Box>
      <img src={src} style={{ maxHeight: '100px', maxWidth: '100%' }} alt="Base64 Content" />
    </Box>
  );
};

export default Base64Display;
