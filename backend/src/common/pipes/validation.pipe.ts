import { ValidationPipe } from '@nestjs/common';

/**
 * Shared ValidationPipe configuration used globally in main.ts.
 * - whitelist: strips properties not declared in the DTO
 * - transform: auto-transforms payloads to DTO class instances
 */
export const globalValidationPipe = new ValidationPipe({
  whitelist: true,
  transform: true,
});
