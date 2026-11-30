import { Link } from 'react-router-dom';
import { SiteNavLinks } from './SiteHeader';
import logoMatchMarcha from '../../assets/images/logo-matchmarcha.jpeg';

export function AppLayout({
  children,
  title = 'MatchMarcha',
  subtitle = '',
  headerNav = <SiteNavLinks />,
  headerRight,
  centerMain = false,
  footerLeft = '© MatchMarcha 2026',
  footerRight = 'Projeto Acadêmico',
  fullWidth,
}) {

  return (
    <div className="app-shell">
      <a className="skip-link" href="#main">
        Pular para o conteúdo
      </a>

      <header className="app-header" role="banner">
        <div className="container app-header__inner">
          <div className="app-header__start">
            <Link className="brand" to="/" aria-label="Ir para a página inicial">
              <img className="brand__mark" src={logoMatchMarcha} alt="" width="40" height="40" />
              <span className="brand__text">
                <span className="brand__title">{title}</span>
                <span className="brand__subtitle">{subtitle}</span>
              </span>
            </Link>

            {headerNav && (
              <nav className="app-nav" aria-label="Navegação principal">
                {headerNav}
              </nav>
            )}
          </div>

          <div className="app-header__actions" aria-label="Ações do cabeçalho">
            {headerRight}
          </div>
        </div>
      </header>

      <main
        id="main"
        className={centerMain ? 'app-main app-main--center' : 'app-main'}
        role="main"
      >
        <div className="container">{children}</div>
        {fullWidth && (
          <div className="full-width-wrapper">
            {fullWidth}
          </div>
        )}
      </main>

      <footer className="app-footer" role="contentinfo">
        <div className="container app-footer__inner">
          <small>{footerLeft}</small>
          <small className="muted">{footerRight}</small>
        </div>
      </footer>
    </div>
  );
}
