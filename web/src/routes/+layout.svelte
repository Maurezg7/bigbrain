<script lang="ts">
	import '../app.css';
	import 'katex/dist/katex.min.css';
	import favicon from '#lib/assets/favicon.svg';
	import SearchBox from '#lib/components/SearchBox.svelte';
	import { page } from '$app/state';
	import type { LayoutProps } from './$types';

	let { children, data }: LayoutProps = $props();
</script>

<svelte:head>
	<link rel="icon" href={favicon} />
</svelte:head>

<header>
	<div class="container bar">
		<a class="brand" href="/" aria-label="BigBrain, inicio">
			<img src={favicon} alt="" width="30" height="30" />
			<span>Big<b>Brain</b></span>
		</a>
		<nav aria-label="Áreas">
			{#each data.areas as area (area.slug)}
				<a
					href="/{area.slug}"
					style:--area={area.color}
					aria-current={page.params.area === area.slug ? 'page' : undefined}
				>
					{area.title}
				</a>
			{/each}
		</nav>
		{#if page.url.pathname !== '/'}
			<div class="search"><SearchBox /></div>
		{/if}
	</div>
</header>

<main>
	{@render children()}
</main>

<footer>
	<div class="container">
		<span>Big<b>Brain</b> · conocimiento universitario abierto</span>
		<span>Hecho con Rust y SvelteKit</span>
	</div>
</footer>

<style>
	header {
		position: sticky;
		top: 0;
		z-index: 10;
		background: var(--bg);
		border-bottom: 3px solid var(--edge);
	}
	.bar {
		display: flex;
		align-items: center;
		gap: 1.5rem;
		min-height: 3.75rem;
	}
	.brand {
		display: flex;
		align-items: center;
		gap: 0.55rem;
		font-family: var(--display);
		font-size: 1.15rem;
		text-transform: uppercase;
	}
	b {
		padding: 0 0.2em;
		background: var(--accent);
		color: var(--accent-fg);
		font-weight: 900;
	}
	nav {
		display: flex;
		flex: 1;
		gap: 0;
		overflow-x: auto;
		scrollbar-width: none;
	}
	nav a {
		padding: 0.35rem 0.6rem;
		border: 1px solid transparent;
		color: var(--text-dim);
		font-family: var(--mono);
		font-size: 0.78rem;
		text-transform: uppercase;
		letter-spacing: 0.04em;
		white-space: nowrap;
	}
	nav a:hover {
		border-color: var(--edge);
		color: var(--text);
	}
	nav a[aria-current='page'] {
		background: var(--accent);
		border-color: var(--accent);
		color: var(--accent-fg);
		font-weight: 700;
	}
	.search {
		width: 17rem;
		font-size: 0.88rem;
	}
	main {
		min-height: calc(100vh - 9rem);
	}
	footer {
		margin-top: 4rem;
		padding: 1.5rem 0;
		border-top: 3px solid var(--edge);
		color: var(--text-faint);
		font-family: var(--mono);
		font-size: 0.78rem;
		text-transform: uppercase;
		letter-spacing: 0.04em;
	}
	footer b {
		font-weight: 700;
	}
	footer .container {
		display: flex;
		flex-wrap: wrap;
		justify-content: space-between;
		gap: 0.5rem;
	}
	@media (max-width: 900px) {
		.bar {
			flex-wrap: wrap;
			gap: 0.4rem 1rem;
			padding: 0.6rem 0;
		}
		nav {
			order: 3;
			flex-basis: 100%;
		}
		.search {
			flex: 1;
			width: auto;
		}
	}
</style>
