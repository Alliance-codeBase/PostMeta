import { marked } from 'marked';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { sanitizeText } from '../sanitize';

type MarkdownViewerData = {
  title: string;
  content: string;
  author: string;
};

export const MarkdownViewer = (_: any) => {
  const { data } = useBackend<MarkdownViewerData>();
  return (
    <Window theme="paper" title={data.title} width={420} height={500}>
      <Window.Content scrollable backgroundColor={'#FFFFFF'}>
        <MarkdownRenderer content={data.content} />
      </Window.Content>
    </Window>
  );
};

type MarkdownRendererProps = {
  content: string;
  sanitize?: boolean;
};

export const MarkdownRenderer = (props: MarkdownRendererProps) => {
<<<<<<< HEAD
  let { content, sanitize = true } = props; // MASSMETA EDIT CHANGE (xss_hotfix): react 19 ignores defaultProps on function components, ORIGINAL: let { content, sanitize } = props;
=======
  let { content, sanitize = true } = props;
>>>>>>> upstream/master

  content = marked(content, { async: false });
  if (sanitize) {
    content = sanitizeText(content, /* advHtml = */ false);
  }

  return <div dangerouslySetInnerHTML={{ __html: content }} />;
};
<<<<<<< HEAD

// MASSMETA EDIT REMOVAL BEGIN (xss_hotfix)
/*
MarkdownRenderer.defaultProps = {
  sanitize: true,
};
*/
// MASSMETA EDIT REMOVAL END
=======
>>>>>>> upstream/master
