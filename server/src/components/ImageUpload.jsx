import React, { useState } from 'react';
import { Box, Label, DropZone, FormGroup } from '@adminjs/design-system';

const ImageUpload = (props) => {
  const { property, record, onChange } = props;
  const [preview, setPreview] = useState(record.params[property.name] || '');

  const onUpload = (files) => {
    if (files && files.length) {
      const file = files[0];
      const reader = new FileReader();
      reader.onloadend = () => {
        const base64String = reader.result;
        setPreview(base64String);
        onChange(property.name, base64String);
      };
      reader.readAsDataURL(file);
    }
  };

  return (
    <FormGroup>
      <Label>{property.label}</Label>
      <DropZone onChange={onUpload} />
      {preview && (
         <Box mt="lg">
           <img src={preview} style={{ maxHeight: '200px', maxWidth: '100%', objectFit: 'contain' }} alt="Preview" />
         </Box>
      )}
    </FormGroup>
  );
};

export default ImageUpload;
