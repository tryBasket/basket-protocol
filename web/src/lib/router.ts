import { useEffect, useState } from 'react';

// Tiny dependency-free hash router. Routes: #/ (explore), #/basket/:id, #/create.
export function useHashRoute(): string {
  const [route, setRoute] = useState<string>(() => window.location.hash || '#/');
  useEffect(() => {
    const onChange = () => setRoute(window.location.hash || '#/');
    window.addEventListener('hashchange', onChange);
    return () => window.removeEventListener('hashchange', onChange);
  }, []);
  return route;
}

export const navigate = (hash: string): void => {
  window.location.hash = hash;
};
