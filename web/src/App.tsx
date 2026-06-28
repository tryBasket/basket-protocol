import { useHashRoute } from './lib/router';
import { Explore } from './pages/Explore';
import { BasketDetail } from './pages/BasketDetail';
import { Create } from './pages/Create';

export function App() {
  const route = useHashRoute();
  const detailMatch = route.match(/^#\/basket\/(.+)$/);

  let page;
  if (detailMatch) page = <BasketDetail id={decodeURIComponent(detailMatch[1])} />;
  else if (route.startsWith('#/create')) page = <Create />;
  else page = <Explore />;

  return (
    <div className="app">
      <header className="topbar">
        <a className="brand" href="#/">
          🧺 Basket
        </a>
        <nav>
          <a href="#/">Explore</a>
          <a href="#/create" className="cta">
            Create
          </a>
        </nav>
      </header>
      <main>{page}</main>
      <footer className="muted">
        Index tokens on Base · self-custodial · contracts in <code>/contracts</code>
      </footer>
    </div>
  );
}
