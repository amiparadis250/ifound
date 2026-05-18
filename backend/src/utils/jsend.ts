import { Response } from 'express';

export function success(res: Response, data: any, statusCode: number = 200) {
  res.status(statusCode).json({ status: 'success', data });
}

export function fail(res: Response, data: any, statusCode: number = 400) {
  res.status(statusCode).json({ status: 'fail', data });
}

export function error(res: Response, message: string, statusCode: number = 500) {
  res.status(statusCode).json({ status: 'error', message });
}
