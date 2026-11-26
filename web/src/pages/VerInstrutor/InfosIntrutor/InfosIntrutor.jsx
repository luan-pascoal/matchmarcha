import { useState } from 'react';
import { CategoryBadges } from '../../Home/CategoryBadges';
import { VehicleCard } from '../VehicleCard/VehicleCard.jsx';
import FotoDefault from '../../../assets/images/icons/user.png';
import './InfosInstrutor.css';

const LIMITE_VEICULOS = 4;

export function InfosInstrutor({ instrutor, veiculos }) {

    const srcFoto = instrutor?.foto
        ? `http://localhost/MatchMarcha/uploads/${instrutor.foto}`
        : FotoDefault;

    const [mostrarTodosVeiculos, setMostrarTodosVeiculos] = useState(false);

    const veiculosVisiveis = mostrarTodosVeiculos ? veiculos : veiculos.slice(0, LIMITE_VEICULOS);
    const veiculosOcultos = veiculos.length - veiculosVisiveis.length;

    function formatarPeriodos(periodos) {
        if (!periodos || periodos.length === 0) return 'Período não informado';

        const nomes = periodos.map(p => p.nome);

        if (nomes.length === 1) return nomes[0];
        if (nomes.length === 2) return `${nomes[0]} e ${nomes[1]}`;

        const ultimo = nomes[nomes.length - 1];
        const resto = nomes.slice(0, -1);
        return `${resto.join(', ')} e ${ultimo}`;
    }

    return (
        <div className="instrutor-page__left">
            <header className="instrutor-profile__header">
                <img
                    className="instrutor-profile__photo"
                    src={srcFoto}
                    alt={`Foto de ${instrutor.nome}`}
                    width={120}
                    height={120}
                />
                <div>
                    <h1 className="instrutor-profile__name">{instrutor.nome}</h1>
                    <p className="instrutor-profile__local">{instrutor.cidade.nome}</p>
                    <p className="instrutor-profile__local">{formatarPeriodos(instrutor.periodos)}</p>
                </div>
            </header>

            <ul className="instrutor-stats">
                <li className="instrutor-stats__item">
                    <p className="instrutor-stats__value">
                        <span className="instrutor-stats__emoji" aria-hidden="true">📅</span>
                        <span>{instrutor.tempoCadastro}</span>
                    </p>
                    <p className="instrutor-stats__label">Tempo de cadastro</p>
                </li>
                <li className="instrutor-stats__item">
                    <p className="instrutor-stats__value">
                        <span className="instrutor-stats__emoji" aria-hidden="true">🚗</span>
                        <span>{instrutor.aulasDadas}</span>
                    </p>
                    <p className="instrutor-stats__label">
                        {instrutor.aulasDadas === 1 ? 'Aula dada' : 'Aulas dadas'}
                    </p>
                </li>
                <li className="instrutor-stats__item">
                    <div className="instrutor-stats__value instrutor-stats__value--badges">
                        <CategoryBadges categoria={instrutor.tipo} className="badge-cat-list--profile" />
                    </div>
                    <p className="instrutor-stats__label">Categorias</p>
                </li>
            </ul>

            <section className="instrutor-about" aria-labelledby="sobre-mim-titulo">
                <h2 id="sobre-mim-titulo" className="instrutor-about__title">
                    Sobre mim
                </h2>
                <p className="instrutor-about__text">
                    {instrutor.descricao || 'Este instrutor ainda não escreveu uma descrição.'}
                </p>
            </section>
            <section className="instrutor-vehicles" aria-labelledby="veiculos-titulo">
                <div className="instrutor-vehicles__header">
                    <h2 id="veiculos-titulo" className="instrutor-vehicles__title">
                        Veículos
                    </h2>
                    <span className="instrutor-vehicles__count">
                        {veiculos.length} {veiculos.length === 1 ? 'veículo' : 'veículos'}
                    </span>
                </div>

                {veiculos.length > 0 ? (
                    <ul className="instrutor-vehicles__list">
                        {veiculosVisiveis.map((veiculo) => (
                            <VehicleCard key={veiculo.id} veiculo={veiculo} />
                        ))}
                    </ul>
                ) : (
                    <p className="instrutor-vehicles__empty muted">
                        Nenhum veículo cadastrado ainda.
                    </p>
                )}

                {veiculos.length > LIMITE_VEICULOS && (
                    <button
                        type="button"
                        className="btn btn--ghost btn--square instrutor-vehicles__mais"
                        onClick={() => setMostrarTodosVeiculos((aberto) => !aberto)}
                        aria-expanded={mostrarTodosVeiculos}
                    >
                        {mostrarTodosVeiculos
                            ? 'Ver menos'
                            : `Ver mais ${veiculosOcultos} ${veiculosOcultos === 1 ? 'veículo' : 'veículos'}`}
                    </button>
                )}
            </section>
        </div>
    );
}