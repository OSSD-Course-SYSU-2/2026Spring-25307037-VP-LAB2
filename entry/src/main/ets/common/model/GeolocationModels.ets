// common/model/GeolocationModels.ets
export interface GeolocationInvoker {
  invoke(origin: string, allow: boolean, retain: boolean): void;
}

export interface GeolocationShowEvent {
  origin: string;
  geolocation: GeolocationInvoker;
}

export interface RoutePoint {
  lat: number;
  lng: number;
}

export interface Position {
  lat: number;
  lng: number;
}